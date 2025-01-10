namespace AT_Menora.HelperProject
{
    public static class Logger
    {
        public static void Error(string message) =>
            Console.WriteLine($"[ERROR][{Environment.CurrentManagedThreadId}][{DateTime.Now}] {message}");

        public static void Warning(string message) =>
            Console.WriteLine($"[WARNING][{Environment.CurrentManagedThreadId}][{DateTime.Now}] {message}");

        public static void Info(string message) =>
            Console.WriteLine($"[INFO][{Environment.CurrentManagedThreadId}][{DateTime.Now}] {message}");

        public static void Step(string message) =>
            Console.WriteLine($"     [STEP][{Environment.CurrentManagedThreadId}][{DateTime.Now}] {message}");
    }
}