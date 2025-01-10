using System.Runtime.CompilerServices;

namespace AT_Menora.HelperProject.Context
{
    /// <summary>
    /// Class for imitation the functional of Feature Context.
    /// </summary>
    public class FeatureDictionary
    {
        /// <summary>
        /// Dictionaries for all threads.
        /// </summary>
        public static Dictionary<int, Dictionary<string, object>> All
        {
            [MethodImpl(MethodImplOptions.Synchronized)]
            get;
        } = new();

        /// <summary>
        /// Dictionary for the current thread.
        /// </summary>
        public static Dictionary<string, object> Current
        {
            [MethodImpl(MethodImplOptions.Synchronized)]
            get
            {
                var currentThreadId = Environment.CurrentManagedThreadId;

                if (!All.ContainsKey(currentThreadId))
                    All[currentThreadId] = new();

                return All[currentThreadId];
            }
        }

        /// <summary>
        /// Clears the dictionary of current thread.
        /// </summary>
        [MethodImpl(MethodImplOptions.Synchronized)]
        public static void Clear() =>
            All[Environment.CurrentManagedThreadId].Clear();

        /// <summary>
        /// Adds the value to the dictionary of current thread.
        /// If value with key already exists then replace on a new value.
        /// </summary>
        /// <param name="key"></param>
        /// <param name="value"></param>
        [MethodImpl(MethodImplOptions.Synchronized)]
        public static void Add(string key, object value)
        {
            var currentThreadId = Environment.CurrentManagedThreadId;

            if (!All.ContainsKey(currentThreadId))
                All[currentThreadId] = new Dictionary<string, object>();

            All[currentThreadId][key] = value;
        }

        /// <summary>
        /// Deletes the value by the key from the dictionary of current thread.
        /// </summary>
        /// <param name="key"></param>
        [MethodImpl(MethodImplOptions.Synchronized)]
        public static void Delete(string key)
        {
            var currentThreadId = Environment.CurrentManagedThreadId;

            if (All.ContainsKey(currentThreadId))
            {
                All[currentThreadId].Remove(key);
            }
            else
                throw new KeyNotFoundException($"The '{key}' key was not present in the Feature dictionary.");
        }

        /// <summary>
        /// Checks does key exist in the dictionary of current thread.
        /// </summary>
        /// <param name="key"></param>
        /// <returns></returns>
        [MethodImpl(MethodImplOptions.Synchronized)]
        public static bool DoesKeyExist(string key) =>
            All.TryGetValue(Environment.CurrentManagedThreadId, out var dictionaryOfCurrentThread) && dictionaryOfCurrentThread.ContainsKey(key);

        /// <summary>
        /// Gets the value by the key from the dictionary of current thread.
        /// </summary>
        /// <typeparam name="T"></typeparam>
        /// <param name="key"></param>
        /// <returns></returns>
        [MethodImpl(MethodImplOptions.Synchronized)]
        public static T Get<T>(string key)
        {
            try
            {
                return (T)All[Environment.CurrentManagedThreadId][key];
            }
            catch (KeyNotFoundException e) when (e.Message.Equals("The given key was not present in the dictionary."))
            {
                throw new KeyNotFoundException($"The '{key}' key was not present in the Feature dictionary.");
            }
        }

        /// <summary>
        /// Tries to check does key exist in the dictionary of current thread.
        /// </summary>
        /// <typeparam name="T"></typeparam>
        /// <param name="key"></param>
        /// <param name="value">If key does not exist, then return default value of T.</param>
        /// <returns></returns>
        [MethodImpl(MethodImplOptions.Synchronized)]
        public static bool TryGetValue<T>(string key, out T value)
        {
            bool result;

            try
            {
                result = All[Environment.CurrentManagedThreadId].TryGetValue(key, out var objectValue);
                value = objectValue.IsNull() ? default : (T)objectValue;
            }
            catch
            {
                result = false;
                value = default;
            }

            return result;
        }

        /// <summary>
        /// Adds key and value to existing dictionary which is present in dictionary of current thread.
        /// If key doesn't exist than adds new one with value as dictionary and adds key and value to this dictionary    
        /// </summary>
        /// <param name="mainKey">key presents in dictionary of current thread</param>
        /// <param name="keyToAdd">key to be added to existed dictionary in dictionary of current thread</param>
        /// <param name="valueToAdd">value to be added to existed dictionary in dictionary of current thread</param>
        [MethodImpl(MethodImplOptions.Synchronized)]
        public static void AddKeyAndValueToExistDictionary(string mainKey, string keyToAdd, object valueToAdd)
        {
            if (TryGetValue(mainKey, out Dictionary<string, object> value))
                value.TryAdd(keyToAdd, valueToAdd);
            else
                Add(mainKey, new Dictionary<string, object>
                {
                    {keyToAdd, valueToAdd}
                });
        }

        /// <summary>
        /// Deletes key and value from existing dictionary which is present in dictionary of current thread.
        /// </summary>
        /// <param name="mainKey">key presents in dictionary of current thread</param>
        /// <param name="keyToDelete">key to be deleted from existed dictionary in dictionary of current thread</param>
        /// <exception cref="KeyNotFoundException"></exception>
        /// <exception cref="NullReferenceException"></exception>
        [MethodImpl(MethodImplOptions.Synchronized)]
        public static void DeleteKeyAndValueFromExistDictionary(string mainKey, string keyToDelete)
        {
            if (!DoesKeyExist(mainKey))
                throw new KeyNotFoundException($"The '{mainKey}' key was not present in the Scenario dictionary of {Environment.CurrentManagedThreadId} thread. ");

            var dictionary = Current[mainKey] as Dictionary<string, object>;

            if (dictionary != null)
            {
                if (!dictionary.Remove(keyToDelete))
                    throw new KeyNotFoundException($"The '{mainKey}' key was not present in the Scenario dictionary. ");
            }
            else
                throw new NullReferenceException($"The value of '{mainKey}' key is null in Scenario dictionary of {Environment.CurrentManagedThreadId} thread. ");
        }
    }
}