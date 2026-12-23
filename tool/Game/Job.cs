using System.ComponentModel;
using System.Runtime.InteropServices;

namespace Mw.Game;

/// <summary>
/// A program that ends when the tool does, whatever ends the tool. A hidden one runs on a desktop
/// of its own, so that nothing of it shows and it never takes the keyboard.
/// </summary>
public sealed unsafe partial class Job : IDisposable
{
    private const uint KillOnClose = 0x2000, Suspended = 4, EveryRight = 0x10000000, KeyDown = 0x100, KeyUp = 0x101;
    private const uint StaysInPlace = 0x4016; // no move, no change of order, not made active, not waited for

    private readonly nint _job, _process, _desktop;
    private readonly int _id;
    private bool _ended;

    public Job(string program, string arguments, bool hidden)
    {
        _job = CreateJobObjectW(0, 0);
        var limits = new Limits { Flags = KillOnClose };
        SetInformationJobObject(_job, 9, &limits, sizeof(Limits));
        var name = $"mw{Environment.ProcessId}";
        if (hidden) _desktop = CreateDesktopW(name, 0, 0, 0, EveryRight, 0);
        fixed (char* on = name)
        fixed (char* command = $"\"{program}\" {arguments}\0".ToCharArray())
        {
            var start = new Startup { Size = sizeof(Startup), Desktop = hidden ? on : null };
            if (!CreateProcessW(0, command, 0, 0, false, Suspended, 0, Path.GetDirectoryName(program)!, &start, out var made))
            {
                throw new Problem($"{program} does not start: {new Win32Exception().Message}");
            }

            (_process, _id) = (made.Process, made.Id);
            AssignProcessToJobObject(_job, _process);
            ResumeThread(made.Thread);
            CloseHandle(made.Thread);
        }
    }

    public bool Ended => _ended || WaitForSingleObject(_process, 0) == 0;

    /// <summary>Presses a key in the program's window, without the keyboard and wherever that window is.</summary>
    public void Press(int key, int scan)
    {
        var down = (nint)(1 | ((scan & 0xFF) << 16) | (scan > 0xFF ? 1 << 24 : 0));
        foreach (var window in Windows())
        {
            PostMessageW(window, KeyDown, key, down);
            PostMessageW(window, KeyUp, key, down | unchecked((nint)0xC0000000));
        }
    }

    public void Resize(int width, int height)
    {
        foreach (var window in Windows()) SetWindowPos(window, 0, 0, 0, width, height, StaysInPlace);
    }

    private List<nint> Windows()
    {
        var found = new List<nint>();
        EnumDesktopWindows(_desktop, (window, _) =>
        {
            GetWindowThreadProcessId(window, out var owner);
            if (owner == _id && IsWindowVisible(window) && GetWindow(window, 4) == 0) found.Add(window);
            return true;
        }, 0);
        return found;
    }

    public void Dispose()
    {
        if (_ended) return;
        TerminateJobObject(_job, 1);
        WaitForSingleObject(_process, 10000);
        _ended = true;
        CloseHandle(_process);
        CloseHandle(_job);
        if (_desktop != 0) CloseDesktop(_desktop);
    }

    [StructLayout(LayoutKind.Sequential)]
    private struct Startup
    {
        public int Size;
        public nint Reserved;
        public char* Desktop;
        public fixed long Rest[10];
    }

    [StructLayout(LayoutKind.Sequential)]
    private struct Made
    {
        public nint Process, Thread;
        public int Id, ThreadId;
    }

    [StructLayout(LayoutKind.Sequential)]
    private struct Limits
    {
        public long Time, TimeOfAll;
        public uint Flags;
        public fixed long Rest[15];
    }

    private delegate bool Visitor(nint window, nint state);

    [LibraryImport("kernel32")]
    private static partial nint CreateJobObjectW(nint security, nint name);

    [LibraryImport("kernel32")]
    private static partial int SetInformationJobObject(nint job, int kind, void* limits, int size);

    [LibraryImport("kernel32")]
    private static partial int AssignProcessToJobObject(nint job, nint process);

    [LibraryImport("kernel32")]
    private static partial int TerminateJobObject(nint job, uint code);

    [LibraryImport("kernel32", SetLastError = true, StringMarshalling = StringMarshalling.Utf16)]
    [return: MarshalAs(UnmanagedType.Bool)]
    private static partial bool CreateProcessW(nint program, char* command, nint a, nint b,
        [MarshalAs(UnmanagedType.Bool)] bool inherit, uint flags, nint environment, string folder, Startup* start, out Made made);

    [LibraryImport("kernel32")]
    private static partial int ResumeThread(nint thread);

    [LibraryImport("kernel32")]
    private static partial uint WaitForSingleObject(nint handle, uint time);

    [LibraryImport("kernel32")]
    private static partial int CloseHandle(nint handle);

    [LibraryImport("user32", StringMarshalling = StringMarshalling.Utf16)]
    private static partial nint CreateDesktopW(string name, nint device, nint mode, uint flags, uint access, nint security);

    [LibraryImport("user32")]
    private static partial int CloseDesktop(nint desktop);

    [LibraryImport("user32")]
    private static partial int EnumDesktopWindows(nint desktop, [MarshalAs(UnmanagedType.FunctionPtr)] Visitor visitor, nint state);

    [LibraryImport("user32")]
    private static partial uint GetWindowThreadProcessId(nint window, out int process);

    [LibraryImport("user32")]
    [return: MarshalAs(UnmanagedType.Bool)]
    private static partial bool IsWindowVisible(nint window);

    [LibraryImport("user32")]
    private static partial nint GetWindow(nint window, uint relation);

    [LibraryImport("user32")]
    private static partial int PostMessageW(nint window, uint message, nint key, nint value);

    [LibraryImport("user32")]
    private static partial int SetWindowPos(nint window, nint after, int x, int y, int width, int height, uint flags);
}
