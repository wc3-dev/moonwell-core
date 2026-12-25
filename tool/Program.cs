using System.Diagnostics;
using System.Text.RegularExpressions;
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
catch (Exception problem) when (problem is Problem or IOException or UnauthorizedAccessException)
{
    Console.Error.WriteLine(problem.Message);
    return 1;
}

bool Run()
{
    var options = args.Where(a => Regex.IsMatch(a, @"^--[\w-]+\z")).ToArray(); // or it is code
    var words = args.Where(a => !options.Contains(a)).ToArray();
    var other = options.FirstOrDefault(o => words is not ["play", ..]
        || (o != "--hidden" && !Look.Kinds.Contains(o[2..])));
    if (other != null) throw new Problem($"there is no {other} here: `mw` alone tells what is");
    var one = words.Length > 1 ? words[1] : "";
    var open = Pipe.Open(Here());
    return words.FirstOrDefault() switch
    {
        "new" when one != "" => New(one),
        "play" => open ? Ask(["play", .. options]) : Play(Looks(options)),
        "stop" => !open || Stop(),
        "do" when one != "" => Ask(["do", one]),
        "look" => Ask(["look", Path.GetFullPath(one == "" ? "look" : one)]),
        "scene" when open => Ask(["scene", one]),
        "scene" => With(
            s => s.Start(new Look(true, "classic", 1280, 720), false) && s.Scenes(one)),
        "twin" when open => throw new Problem("a game is open: `mw stop` closes it"),
        "twin" => With(s => s.Twin(one)),
        "build" => With(s => s.Write()),
        // a map as `mw play` makes it, for a look without the game
        "pack" when one != "" => With(s => s.Write(Path.GetFullPath(one))),
        // for a new version of the game: writes tool/data
        "generate" when one != "" => Say(Generate.All(Paths.Game, one)),
        _ => Say(help) && args.Length == 0,
    };
}

bool Say(string text)
{
    Console.WriteLine(text);
    return true;
}

bool Stop()
{
    Ask(["stop"]);
    while (Pipe.Open(Here())) Thread.Sleep(20); // it takes a moment to close
    return true;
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
    var folder = new DirectoryInfo(".");
    while (folder != null && !File.Exists(Path.Combine(folder.FullName, "mw.json")))
    {
        folder = folder.Parent;
    }

    return folder?.FullName ?? Path.GetFullPath(".");
}

static bool New(string name)
{
    var folder = Path.TrimEndingDirectorySeparator(Path.GetFullPath(name));
    if (Path.Exists(folder)) throw new Problem($"{folder} is there already");
    foreach (var (file, path) in Project.Files(Path.Combine(AppContext.BaseDirectory, "new")))
    {
        var to = Path.Combine(folder, file);
        Directory.CreateDirectory(Path.GetDirectoryName(to)!);
        File.Copy(path, to);
        if (file is not ("mw.json" or "map.w3x/war3map.wts")) continue; // these name the map
        File.WriteAllText(to, File.ReadAllText(path)
            .Replace("VERSION", Project.Version).Replace("New map", Path.GetFileName(folder)));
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
    session.Waits = words => // nobody who asks waits for another map's game, and `mw stop` ends it
    {
        while (requests.TryDequeue(out var request))
        {
            var stop = request.Asked is ["stop"];
            if (!stop) request.Say(words);
            request.Finish(stop);
            if (stop) throw new Problem("stopped before the game was open");
        }
    };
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
                    ["do", var code] => session.Do(code, () => request.Gone),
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
