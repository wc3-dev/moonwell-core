using System.Diagnostics;
using Mw;
using Mw.Game;

[assembly: System.Runtime.Versioning.SupportedOSPlatform("windows")]

const string help = """
    mw new <name>         makes a folder with a small map that plays
    mw play               opens the game on the map, and plays it again at each save
                          --hidden: nothing shows. --classic, --reforged: the graphics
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
    var options = args.Where(a => a.StartsWith("--")).ToHashSet();
    var words = args.Where(a => !a.StartsWith("--")).ToArray();
    var one = words.Length > 1 ? words[1] : "";
    switch (words.FirstOrDefault())
    {
        case "new" when one != "":
            return New(one);
        case "play":
            if (Pipe.Open) return Pipe.Ask(Here(), args, Console.WriteLine);
            return Play(options);
        case "stop":
            return !Pipe.Open || Pipe.Ask(Here(), args, Console.WriteLine);
        case "do" when one != "":
        case "look":
            return Pipe.Open ? Pipe.Ask(Here(), args, Console.WriteLine) : throw new Problem("no game is open: `mw play` opens one");
        case "scene":
            if (Pipe.Open) return Pipe.Ask(Here(), args, Console.WriteLine);
            using (var session = new Session(new Project(Here()), Console.WriteLine))
            {
                return session.Start(new Look(true, "classic", 1280, 720), false) && session.Scenes(one);
            }

        case "twin":
            if (Pipe.Open) throw new Problem("a game is open: `mw stop` closes it");
            using (var session = new Session(new Project(Here()), Console.WriteLine))
            {
                return session.Twin(one);
            }

        case "build":
            using (var session = new Session(new Project(Here()), Console.WriteLine))
            {
                var file = session.Finish();
                if (file != null) Console.WriteLine(file);
                return file != null;
            }

        case "pack" when one != "": // a map as `mw play` makes it, for a look without the game
            using (var session = new Session(new Project(Here()), Console.WriteLine))
            {
                return session.Pack(Path.GetFullPath(one));
            }

        case "generate" when one != "": // for a new version of the game: writes tool/data
            Console.WriteLine(Generate.All(Paths.Game, one));
            return true;
        default:
            Console.WriteLine(help);
            return args.Length == 0;
    }
}

// The map's folder: this one or the nearest above it.
string Here()
{
    for (var folder = new DirectoryInfo("."); folder != null; folder = folder.Parent)
    {
        if (File.Exists(Path.Combine(folder.FullName, "mw.json"))) return folder.FullName;
    }

    return Path.GetFullPath(".");
}

bool New(string name)
{
    var folder = Path.GetFullPath(name);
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
        File.WriteAllText(path, File.ReadAllText(path).Replace("New map", Path.GetFileName(folder)).Replace("VERSION", Project.Version));
    }

    Console.WriteLine($"{folder}\n`mw play` in it opens the game");
    return true;
}

// Opens the game, plays every save and does what other terminals ask for, until the game closes.
bool Play(HashSet<string> options)
{
    var project = new Project(Here());
    using var session = new Session(project, Console.WriteLine);
    var look = new Look(options.Contains("--hidden"),
        options.Contains("--classic") ? "classic" : options.Contains("--reforged") ? "reforged" : null);
    var opened = Stopwatch.StartNew();
    if (!session.Start(look, true)) return false;
    Console.WriteLine($"open after {opened.Elapsed.TotalSeconds:0} s: a save plays the map again, Ctrl+C closes the game");

    var ended = false;
    Console.CancelKeyPress += (_, e) => e.Cancel = ended = true;
    using var saves = new Saves(project);
    var requests = Pipe.Serve();
    while (!ended && session.Open)
    {
        session.Hear();
        if (saves.Next(out var since, out var other))
        {
            session.Play(since);
            foreach (var file in other) Console.WriteLine($"{file} has changed: `mw play` opens the game again with it");
        }

        if (requests.TryDequeue(out var request))
        {
            session.Say = request.Say;
            var well = false;
            try
            {
                if (request.Folder != project.Folder) throw new Problem($"the open game plays {project.Folder}");
                if (request.Args[0] == "stop") ended = well = true;
                else well = Answer(session, look, request.Args);
            }
            catch (Problem problem)
            {
                request.Say(problem.Message);
            }

            session.Say = Console.WriteLine;
            request.Finish(well);
        }

        Thread.Sleep(4);
    }

    if (!ended) Console.WriteLine("the game has closed");
    return true;
}

bool Answer(Session session, Look look, string[] asked)
{
    var one = asked.Length > 1 ? asked[1] : "";
    switch (asked[0])
    {
        case "play": return session.Start(look, true);
        case "scene": return session.Scenes(one);
        case "do": return session.Do(one);
        case "look":
            session.Picture(one == "" ? "look" : one);
            return true;
        default: throw new Problem($"the open game can't do {asked[0]}: `mw stop` closes it");
    }
}
