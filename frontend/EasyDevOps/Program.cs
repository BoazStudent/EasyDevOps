// EasyDevOps - eerste versie van de frontend voor ITM
// Gebaseerd op de tutorial ".NET - Hello World in 5 minutes".
// In plaats van "Hello, World!" toont de app EasyDevOps met een ITM-logo.

string[] logo =
{
    @"  _____ _______ __  __ ",
    @" |_   _|__   __|  \/  |",
    @"   | |    | |  | \  / |",
    @"   | |    | |  | |\/| |",
    @"  _| |_   | |  | |  | |",
    @" |_____|  |_|  |_|  |_|",
};

Console.WriteLine();
Console.ForegroundColor = ConsoleColor.Cyan;
foreach (string regel in logo)
{
    Console.WriteLine(regel);
}
Console.ForegroundColor = ConsoleColor.Yellow;
Console.WriteLine(" ======================");
Console.WriteLine("  Internationale");
Console.WriteLine("  Transport Maatschappij");
Console.WriteLine(" ======================");
Console.ResetColor();

Console.WriteLine();
Console.ForegroundColor = ConsoleColor.Green;
Console.WriteLine("EasyDevOps");
Console.ResetColor();
Console.WriteLine("Versie 0.1 - frontend");
Console.WriteLine("The current time is " + DateTime.Now);
Console.WriteLine();
