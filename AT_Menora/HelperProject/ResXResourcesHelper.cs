using System.Collections;
using System.Resources.NetStandard;

namespace AT_Menora.HelperProject
{
    public static class ResXResourcesHelper
    {
        /// <summary>
        /// Gets data from resource file (with .RESX extension) as Dictionary.
        /// </summary>
        /// <param name="path"></param>
        /// <returns></returns>
        public static Dictionary<string, string> GetResXResourceAsDictionary(string path)
        {
            var dictionary = new Dictionary<string, string>();
            var resourceReader = new ResXResourceReader(path);

            foreach (DictionaryEntry d in resourceReader)
            {
                var key = (string)d.Key;
                key = char.ToLower(key[0]) + key[1..];
                dictionary.Add(key, (string)d.Value);
            }

            return dictionary;
        }
    }
}