using System.Buffers.Binary;
using System.IO.Compression;
using System.Text;

namespace Mw.Game;

/// <summary>
/// The files of the installed game, read from its storage. The names are as in
/// <c>scripts\common.j</c>; a file of the installed language comes before the general one.
/// </summary>
public sealed class Storage
{
    private readonly string _data;
    private readonly Dictionary<(ulong, byte), (int Archive, long At, int Size)> _index = [];
    private readonly Dictionary<UInt128, byte[]> _encoded = [];
    private readonly Dictionary<string, UInt128> _names = new(StringComparer.OrdinalIgnoreCase);

    public Storage(string game)
    {
        _data = Path.Combine(game, "Data");
        var info = File.ReadAllLines(Path.Combine(game, ".build.info")).Select(l => l.Split('|')).ToList();
        var head = info[0].Select(c => c.Split('!')[0]).ToList();
        var active = info.Skip(1).First(row => row[head.IndexOf("Active")] == "1");
        Version = active[head.IndexOf("Version")];
        var key = active[head.IndexOf("Build Key")];
        var config = File.ReadLines(Path.Combine(_data, "config", key[..2], key[2..4], key))
            .Select(l => l.Split(" = ")).Where(l => l.Length == 2).ToDictionary(l => l[0], l => l[1].Split(' '));
        ReadIndex();
        ReadKeys(Convert.FromHexString(config["encoding"][1]));
        var root = Encoded(_encoded[Number(Convert.FromHexString(config["root"][0]))]);
        foreach (var line in Encoding.UTF8.GetString(root!).Split('\n'))
        {
            var parts = line.TrimEnd('\r').Split('|');
            if (parts.Length > 1 && parts[1].Length == 32)
            {
                _names.TryAdd(parts[0], Number(Convert.FromHexString(parts[1])));
            }
        }
    }

    public string Version { get; }

    public string Text(string name)
    {
        var path = name.Replace('\\', '/');
        foreach (var place in new[] { "War3.w3mod:_locales/enus.w3mod:", "War3.w3mod:" })
        {
            if (_names.TryGetValue(place + path, out var content) && _encoded.TryGetValue(content, out var key)
                && Encoded(key) is { } bytes)
            {
                return Encoding.UTF8.GetString(bytes).TrimStart('\uFEFF').Replace("\r", "");
            }
        }

        throw new FileNotFoundException($"the game has no {name}");
    }

    private static UInt128 Number(ReadOnlySpan<byte> bytes) => BinaryPrimitives.ReadUInt128BigEndian(bytes);

    // The launcher and the game keep these files open.
    private static FileStream Open(string path) =>
        new(path, FileMode.Open, FileAccess.Read, FileShare.ReadWrite | FileShare.Delete);

    // The newest .idx of each bucket: 9 bytes of a key, 5 of archive and place, 4 of size.
    private void ReadIndex()
    {
        var files = Directory.EnumerateFiles(Path.Combine(_data, "data"), "*.idx")
            .GroupBy(f => Path.GetFileName(f)[..2]).Select(g => g.MaxBy(f => Path.GetFileName(f))!);
        foreach (var file in files)
        {
            using var stream = Open(file);
            var bytes = new byte[stream.Length];
            stream.ReadExactly(bytes);
            var at = (8 + BinaryPrimitives.ReadInt32LittleEndian(bytes) + 15) & ~15;
            var end = at + 8 + BinaryPrimitives.ReadInt32LittleEndian(bytes.AsSpan(at));
            for (at += 8; at + 18 <= end; at += 18)
            {
                var place = ((long)bytes[at + 9] << 32) | BinaryPrimitives.ReadUInt32BigEndian(bytes.AsSpan(at + 10));
                var size = BinaryPrimitives.ReadInt32LittleEndian(bytes.AsSpan(at + 14));
                _index.TryAdd(Short(bytes.AsSpan(at)), ((int)(place >> 30), place & 0x3FFFFFFF, size));
            }
        }
    }

    private static (ulong, byte) Short(ReadOnlySpan<byte> key) => (BinaryPrimitives.ReadUInt64BigEndian(key), key[8]);

    // Pages that give, for the key of a content, the key it is stored under.
    private void ReadKeys(byte[] key)
    {
        var bytes = Encoded(key) ?? throw new IOException("the game's storage is not complete");
        var (content, stored) = (bytes[3], bytes[4]);
        var page = BinaryPrimitives.ReadUInt16BigEndian(bytes.AsSpan(5)) * 1024;
        var pages = BinaryPrimitives.ReadInt32BigEndian(bytes.AsSpan(9));
        var start = 22 + BinaryPrimitives.ReadInt32BigEndian(bytes.AsSpan(18)) + pages * 32;
        for (var p = 0; p < pages; p++)
        {
            for (var at = start + p * page; at < start + (p + 1) * page && bytes[at] > 0; at += 6 + content + bytes[at] * stored)
            {
                _encoded.TryAdd(Number(bytes.AsSpan(at + 6, content)), bytes.AsSpan(at + 6 + content, stored).ToArray());
            }
        }
    }

    // A file in an archive: 30 bytes of its own, then chunks that are plain (N) or packed (Z).
    private byte[]? Encoded(byte[] key)
    {
        if (!_index.TryGetValue(Short(key), out var place)) return null;
        var raw = new byte[place.Size];
        using (var archive = Open(Path.Combine(_data, "data", $"data.{place.Archive:D3}")))
        {
            archive.Position = place.At;
            archive.ReadExactly(raw);
        }

        var bytes = raw.AsSpan(30);
        var at = BinaryPrimitives.ReadInt32BigEndian(bytes[4..]);
        var sizes = new List<int>();
        for (var c = 12; c < at; c += 24) sizes.Add(BinaryPrimitives.ReadInt32BigEndian(bytes[c..]));
        if (at == 0) (at, sizes) = (8, [bytes.Length - 8]);
        var file = new MemoryStream();
        foreach (var size in sizes)
        {
            var chunk = bytes.Slice(at + 1, size - 1).ToArray();
            if (bytes[at] == 'Z') new ZLibStream(new MemoryStream(chunk), CompressionMode.Decompress).CopyTo(file);
            else file.Write(chunk);
            at += size;
        }

        return file.ToArray();
    }
}
