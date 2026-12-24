using System.Diagnostics;
using Mw;
using Mw.Game;

const string help = """
    mw new <name>         makes a folder with a small map that plays
    mw play               opens the game on the map, and plays it again at each save
                          --hidden: nothing of it shows
                          --classic, --reforged, --definitive: the graphics
    mw scene [name]       plays the scenes with that in their name or file, or all
    mw do "<code>"        runs code in the open game and prints what it returns
    mw look [file]        saves a picture of the open game
    mw twin [scene]       plays as two different players and compares
    mw stop               closes the open game
    mw build              checks everything and writes the finished map to build/
    """;

try
{
    return Run() ? 0 : 1;
}
catch (Problem problem)
{
    Console.Error.WriteLine(problem.Message);
    return 1;
}

bool Run()
{
    var options = args.Where(a => a.StartsWith("--")).ToArray();
    var words = args.Where(a => !a.StartsWith("--")).ToArray();
    var other = options.FirstOrDefault(o => o != "--hidden" && !Look.Kinds.Contains(o[2..]));
    if (other != null) throw new Problem($"there is no {other}: `mw` alone tells what there is");
    var one = words.Length > 1 ? words[1] : "";
    var open = Pipe.Open(Here());
    switch (words.FirstOrDefault())
    {
        case "new" when one != "":
            return New(one);
        case "play":
            return open ? Ask(["play", .. options]) : Play(Looks(options));
        case "stop":
            return !open || Ask(["stop"]);
        case "do" when one != "":
            return Ask(["do", one]);
        case "look":
            return Ask(["look", Path.GetFullPath(one == "" ? "look" : one)]);
        case "scene" when open:
            return Ask(["scene", one]);
        case "scene":
            return With(s => s.Start(new Look(true, "classic", 1280, 720), false) && s.Scenes(one));
        case "twin":
            if (open) throw new Problem("a game is open: `mw stop` closes it");
            return With(s => s.Twin(one));
        case "build":
            return With(s => s.Write());
        case "pack" when one != "": // a map as `mw play` makes it, for a look without the game
            return With(s => s.Write(Path.GetFullPath(one)));
        case "generate" when one != "": // for a new version of the game: writes tool/data
            Console.WriteLine(Generate.All(Paths.Game, one));
            return true;
        default:
            Console.WriteLine(help);
            return args.Length == 0;
    }
}

bool With(Func<Session, bool> act)
{
    using var session = new Session(new Project(Here()), Console.WriteLine);
    return act(session);
}

bool Ask(string[] asked)
{
    if (!Pipe.Open(Here())) throw new Problem("no game is open here: `mw play` opens one");
    return Pipe.Ask(Here(), asked, Console.WriteLine);
}

static Look Looks(string[] options) =>
    new(options.Contains("--hidden"), Look.Kinds.FirstOrDefault(k => options.Contains("--" + k)));

// The map's folder: this one or the nearest above it.
static string Here()
{
    for (var folder = new DirectoryInfo("."); folder != null; folder = folder.Parent)
    {
        if (File.Exists(Path.Combine(folder.FullName, "mw.json"))) return folder.FullName;
    }

    return Path.GetFullPath(".");
}

static bool New(string name)
{
    var folder = Path.TrimEndingDirectorySeparator(Path.GetFullPath(name));
    if (Directory.Exists(folder)) throw new Problem($"{folder} is there already");
    foreach (var (file, path) in Project.Files(Path.Combine(AppContext.BaseDirectory, "new")))
    {
        var to = Path.Combine(folder, file);
        Directory.CreateDirectory(Path.GetDirectoryName(to)!);
        File.Copy(path, to);
    }

    foreach (var file in new[] { "mw.json", "map.w3x/war3map.wts" })
    {
        var path = Path.Combine(folder, file);
        File.WriteAllText(path, File.ReadAllText(path)
            .Replace("New map", Path.GetFileName(folder)).Replace("VERSION", Project.Version));
    }

    Console.WriteLine($"{folder}\n`mw play` in it opens the game");
    return true;
}

// Opens the game, plays every save and does what other terminals ask for, until the game closes.
static bool Play(Look look)
{
    var project = new Project(Here());
    using var saves = new Saves(project); // what is saved as the game opens is played then
    var requests = Pipe.Serve(project.Folder); // and who asks waits for it
    using var session = new Session(project, Console.WriteLine);
    if (!session.Start(look, true)) return false;
    Console.WriteLine("Ctrl+C closes the game");
    var ended = false;
    while (!ended && session.Open)
    {
        var (request, well) = ((Request?)null, false);
        try
        {
            session.Hear();
            if (saves.Next(out var since, out var other))
            {
                session.Play(since);
                foreach (var file in other) session.Say(file + Session.Reopen);
            }

            if (requests.TryDequeue(out request))
            {
                session.Say = request.Say;
                var asked = request.Asked;
                if (asked is ["play", _, ..]) look = Looks(asked);
                well = asked switch
                {
                    ["play", ..] => session.Start(look, true),
                    ["scene", var which] => session.Scenes(which),
                    ["do", var code] => session.Do(code),
                    ["look", var file] => session.Picture(file),
                    _ => ended = true,
                };
            }
        }
        catch (Exception e) when (request != null || session.Open) // it costs nobody the open game
        {
            session.Say(e is Problem ? e.Message : e.ToString());
        }

        session.Say = Console.WriteLine;
        request?.Finish(well);
        Thread.Sleep(4);
    }

    if (!ended) Console.WriteLine("the game has closed");
    return true;
}
