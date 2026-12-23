using System.Diagnostics;
using Mw;
using Mw.Code;

if (args is ["lua", var file])
{
    var read = Luau.Read(file, File.ReadAllText(file).Replace("\r", ""));
    Console.WriteLine(read.Lua);
    foreach (var line in read.Declares) Console.Error.WriteLine(line);
}
else if (args is ["generate", var folder])
{
    Console.WriteLine(Generate.All(@"C:\Program Files (x86)\Warcraft III", folder));
}
else if (args is ["checkcore"])
{
    var here = AppContext.BaseDirectory;
    var watch = Stopwatch.StartNew();
    var names = new Names(here);
    var files = Directory.GetFiles(Path.Combine(here, "core"), "*.luau").Order().ToDictionary(
        f => "core/" + Path.GetFileNameWithoutExtension(f), f => File.ReadAllText(f));
    var declares = files.Where(f => f.Key != "core/start").SelectMany(f => Luau.Read(f.Key, f.Value).Declares).ToList();
    Console.WriteLine($"{watch.ElapsedMilliseconds} ms names");
    using var checker = new Checker(here);
    foreach (var p in checker.Check(files.Keys, files.Select(f => new Module(f.Key, f.Value, "core")), null, [names.ForCore(declares)]))
    {
        Console.WriteLine($"{p.Module}.luau:{p.Line}:{p.Column}: {string.Join(' ', p.Message.Split((char[]?)null, StringSplitOptions.RemoveEmptyEntries))}");
    }
    Console.WriteLine($"{watch.ElapsedMilliseconds} ms");
}
