using System.Collections.Concurrent;

namespace AT_Menora.HelperProject.Context
{
    public static class ThreadSharedDictionary
    {
        public static ConcurrentDictionary<string, object> Instance = new();
    }
}