using AT_Menora.Core.WorkWithCore;
using AT_Menora.HelperProject;
using Newtonsoft.Json;
using Newtonsoft.Json.Linq;
using System.Runtime.Serialization;
using System.Security.Cryptography;
using System.Text;
using System.Text.RegularExpressions;

namespace AT_Menora.HelperProject
{
    /// <summary>
    /// Auxiliary methods.
    /// </summary>
    public static class SupportMethods
    {
        /// <summary>
        /// Adds value to JSON object.
        /// </summary>
        /// <param name="jsonValue"></param>
        /// <param name="settingValue"></param>
        /// <returns></returns>
        public static string AddValueToJson(JObject jsonValue, string settingValue)
        {
            string result;
            var neededValue = new Dictionary<string, object>();
            foreach (var y in jsonValue)
                neededValue.Add(y.Key, y.Value);

            if (settingValue.StartsWith("[") && settingValue.EndsWith("]"))
            {
                var settings = JsonConvert.DeserializeObject<List<Dictionary<string, object>>>(settingValue);

                foreach (var i in settings)
                    if (i.ContainsValue(jsonValue.First.First.ToString()))
                    {
                        settings.Remove(i);
                        break;
                    }

                settings.Add(neededValue);

                result = JsonConvert.SerializeObject(settings);
            }
            else
            {
                var setting = JsonConvert.DeserializeObject<Dictionary<string, object>>(settingValue);

                foreach (var i in neededValue)
                    if (setting.ContainsKey(i.Key))
                        setting[i.Key] = i.Value;
                    else
                        setting.Add(i.Key, i.Value);

                result = JsonConvert.SerializeObject(setting);
            }

            return result.Replace(" ", string.Empty)
                .Replace("\\r", string.Empty).Replace("\\n", string.Empty).Replace("\\", string.Empty)
                .Replace("\"[", "[").Replace("]\"", "]");
        }

        /// <summary>
        /// Compares two numbers of type string as double, with error in percentages.
        /// </summary>
        /// <param name="x">First number to compare.</param>
        /// <param name="y">Precision in percentages of the first number.</param>
        /// <returns>Comparison result (true/false).</returns>
        public static bool EqualsDouble(double x, double y)
        {
            var epsilon = Math.Max(Math.Abs(x), Math.Abs(y)) * 1E-15;
            return Math.Abs(x - y) <= epsilon;
        }

        /// <summary>
        /// Compares two strings if convertible to double.
        /// </summary>
        /// <param name="x"></param>
        /// <param name="y"></param>
        /// <returns></returns>
        public static bool EqualsDouble(string x, string y) =>
            EqualsDouble(double.Parse(x), double.Parse(y));

        /// <summary>
        /// Compares two numbers of type double, with error in percentages.
        /// </summary>
        /// <param name="x">First number to compare.</param>
        /// <param name="y">Second number to compare.</param>
        /// <param name="precision">Precision in percentages of the first number.</param>
        /// <returns>Comparison result (true/false).</returns>
        public static bool EqualsDouble(double x, double y, double precision) =>
            Math.Abs(x - y) <= Math.Abs(x * precision / 100);

        /// <summary>
        /// Compares two numbers of type int, with error in percentages.
        /// </summary>
        /// <param name="x"></param>
        /// <param name="y"></param>
        /// <param name="precision"></param>
        /// <returns></returns>
        public static bool EqualsInt(int x, int y, double precision) =>
            Math.Abs(x - y) <= Math.Abs(x * precision / 100);

        /// <summary>
        /// Compares two numbers of type double, with error in percentages.
        /// </summary>
        /// <param name="x">First number to compare.</param>
        /// <param name="y">Second number to compare.</param>
        /// <param name="precision">Precision in percentages of the first number.</param>
        /// <returns>Comparison result (true/false).</returns>
        public static bool EqualsDouble(string x, string y, double precision) =>
            EqualsDouble(double.Parse(x), double.Parse(y), precision);

        /// <summary>
        /// Generates value in date format based on current date and time with precision down
        /// to milliseconds in "ddMMMyyyyHHmmssfff" format.
        /// </summary>
        /// <returns></returns>
        public static string GetUniqueValue() =>
            $"{DateTimeHelper.GetCurrentDate("ddMMMyyyyHHmmssfff")}" +
            $"{Environment.CurrentManagedThreadId}";

        /// <summary>
        /// Generates uniquue email based on current date and time with precision down
        /// to milliseconds in "ddMMMyyyyHHmmssfff" format.
        /// </summary>
        /// <returns></returns>
        public static string GetUniqueEmail(string domain = null) =>
            $"{DateTimeHelper.GetCurrentDate("ddMMMyyyyHHmmssfff")}" +
            $"{Environment.CurrentManagedThreadId}" + $"{domain ?? "@gmail.com"}";

        /// <summary>
        /// Generates value in date format based on current date and time with precision down 
        /// to milliseconds in "ddMMMyyyyHHmmssfff" format with a specific length.
        /// </summary>
        /// <returns></returns>
        public static string GetUniqueValue(int length)
        {
            var uniqueValue = GetUniqueValue();
            if (uniqueValue.Length > length)
                uniqueValue = uniqueValue.Substring(uniqueValue.Length - length, length);
            else
                while (uniqueValue.Length != length)
                    uniqueValue += GetUniqueString(Lang.En, 1);
            return uniqueValue;
        }

        /// <summary>
        /// Generates a signature for HMACSHA512.
        /// (for example, is used in the request to simulate the CallBack from a payment systems).
        /// </summary>
        /// <param name="message">Data for creating a signature.</param>
        /// <param name="key">The value of the setting for salt.</param>
        /// <returns>Signature</returns>
        public static string GenerateSignatureHMACSHA512(string key, string message)
        {
            var secretKeyBytes = Encoding.UTF8.GetBytes(key);
            var inputBytes = Encoding.UTF8.GetBytes(message);
            using var hmac = new HMACSHA512(secretKeyBytes);
            var hashValue = hmac.ComputeHash(inputBytes);
            var signature = Convert.ToBase64String(hashValue);

            return signature;
        }

        /// <summary>
        /// Generates a signature for SHA1.
        /// (for example, is used in the request to simulate the CallBack from a payment systems).
        /// </summary>
        /// <param name="data">Data for creating a signature.</param>
        /// <param name="settingValue">The value of the setting for salt.</param>
        /// <returns>Signature</returns>
        public static string GetSha1String(Dictionary<string, object> data, string settingValue)
        {
            var stringData = data.Aggregate<KeyValuePair<string, object>, string>(null, (current, i) => current + $"{i.Key}:{i.Value};");
            stringData += settingValue;
            return GenerateSignatureSha1(stringData);
        }

        /// <summary>
        /// Generates a signature for SHA1.
        /// (for example, is used in the request to simulate the CallBack from a payment systems).
        /// </summary>
        /// <param name="inputString">String to code.</param>
        /// <returns>Signature</returns>
        public static string GenerateSignatureSha1(string inputString) =>
            GenerateSignature(SHA1.Create(), inputString);

        /// <summary>
        /// Generates a signature for SHA256.
        /// (for example, is used in the request to simulate the CallBack from a payment systems).
        /// </summary>
        /// <param name="inputString">String to code.</param>
        /// <returns>Signature</returns>
        public static string GenerateSignatureSha256(string inputString) =>
            GenerateSignature(SHA256.Create(), inputString);

        /// <summary>
        /// Generates a signature for SHA512.
        /// (for example, is used in the request to simulate the CallBack from a payment systems).
        /// </summary>
        /// <param name="inputString">String to code.</param>
        /// <returns>Signature</returns>
        public static string GenerateSignatureSha512(string inputString) =>
            GenerateSignature(SHA512.Create(), inputString);

        /// <summary>
        /// Generates a signature by selected algorithm.
        /// </summary>
        /// <param name="algorithm">SHA256 or SHA512 or other.</param>
        /// <param name="inputString">String to code.</param>
        /// <returns></returns>
        public static string GenerateSignature(HashAlgorithm algorithm, string inputString)
        {
            var sb = new StringBuilder();
            foreach (var b in algorithm.ComputeHash(Encoding.UTF8.GetBytes(inputString)))
                sb.Append(b.ToString("X2"));

            return sb.ToString();
        }

        /// <summary>
        /// Converts String to encoding md5.
        /// </summary>
        /// <param name="inputString">String for conversion.</param>
        /// <returns>String in the form encoding md5.</returns>
        public static string GenerateMd5String(string inputString)
        {
            var md5 = MD5.Create();
            var data = md5.ComputeHash(Encoding.UTF8.GetBytes(inputString));
            var sBuilder = new StringBuilder();
            foreach (var t in data) sBuilder.Append(t.ToString("x2"));
            return sBuilder.ToString();
        }

        /// <summary>
        /// Gets url from email html text.
        /// </summary>
        /// <param name="htmlText"></param>
        /// <param name="urlIndex">Index of your url.</param>
        /// <returns></returns>
        public static string GetUrlFromHtml(string htmlText, int urlIndex)
        {
            //Search all urls
            var parsedText = htmlText.Split(new[] { "http" }, StringSplitOptions.None);
            //Get All urls
            var allUrls = new string[parsedText.Length - 1];//parsedText.Length-1 - parsedText[0] hasn't urls
            for (var i = 1; i < parsedText.Length; i++) allUrls[i - 1] = parsedText[i].Split('"')[0];
            //Return url by index
            return "http" + allUrls[urlIndex];
        }

        /// <summary>
        /// Creates unique String.
        /// </summary>
        /// <param name="howLongStringIs">Length of string.</param>
        /// <returns></returns>
        public static string GetUniqueString(Lang lang = Lang.En, int howLongStringIs = 5)
        {
            var random = new Random();
            var chars = lang switch
            {
                Lang.En => "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ",
                Lang.Ar => "أ ب ج د ﻩ و ز ح ط ي ك ل م ن س ع ف ص ق ر ش ت ث خ ذ ض ظ غ"
            };

            var generatedString = new string(Enumerable.Repeat(chars, howLongStringIs)
                .Select(s => s[random.Next(s.Length)]).ToArray());
            return generatedString;
        }

        public static string GetUniqueNumberString(int Length)
        {
            string Alphabet = "1234567890";
            StringBuilder sb = new StringBuilder(Length - 1);
            int Position = 0;

            for (int i = 0; i < Length; i++)
            {
                Position = new Random().Next(0, Alphabet.Length - 1);
                sb.Append(Alphabet[Position]);
            }
            return sb.ToString();
        }

        /// <summary>
        /// Generates Unique password according to given string length.
        /// </summary>
        /// <param name="howLongStringIs"></param>
        /// <returns></returns>
        public static string GetUniquePassword(int howLongStringIs = 8)
        {
            var password = string.Empty;
            var random = new Random();
            const string chars = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ1234567890!@#$";
            var charGroups = new[]
            { "abcdefghijklmnopqrstuvwxyz",
                "ABCDEFGHIJKLMNOPQRSTUVWXYZ",
                "1234567890",
                "!@#$"
            };
            
            for (var i = 0; i < 4; i++)
            {
                password += charGroups[2][random.Next(charGroups[2].Length)];
                password += charGroups[3][random.Next(charGroups[3].Length)];
                password += charGroups[0][random.Next(charGroups[0].Length)];
                password += charGroups[1][random.Next(charGroups[1].Length)];
            }
            
            for (var i = password.Length; i < howLongStringIs; i++)
                password += chars[random.Next(chars.Length)];

            return password;
        }

        /// <summary>
        /// Generates Unique password for Crypto according to given string length.
        /// </summary>
        /// <param name="howLongStringIs"></param>
        /// <returns></returns>
        public static string GetUniquePasswordCrypto(int howLongStringIs = 5)
        {
            var random = new Random();
            const string chars = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ1234567890!\";%:?*()_+=@#$^&";
            var charGroups = new[] { "abcdefghijklmnopqrstuvwxyz", "ABCDEFGHIJKLMNOPQRSTUVWXYZ",
                "1234567890", "!\";%:?*()_+=@#$^&" };
            var password = string.Empty;

            for (var i = 0; i < howLongStringIs - 4; i++)
                password += chars[random.Next(chars.Length)];

            if (!Regex.IsMatch(password, @"\d"))
                password += charGroups[2][random.Next(charGroups[2].Length)];
            if (!Regex.IsMatch(password, @"[!\"" ;%:?*()_+=@#$^&]"))
                password += charGroups[3][random.Next(charGroups[3].Length)];
            if (!Regex.IsMatch(password, @"[a-z]"))
                password += charGroups[0][random.Next(charGroups[0].Length)];
            if (!Regex.IsMatch(password, @"[A-Z]"))
                password += charGroups[1][random.Next(charGroups[1].Length)];

            for (var i = password.Length; i < howLongStringIs; i++)
                password += chars[random.Next(chars.Length)];

            return password;
        }

        /// <summary>
        /// Generates unique Int according to given length.
        /// </summary>
        /// <param name="howLongStringIs"></param>
        /// <returns></returns>
        public static string GetUniqueInt(int howLongStringIs = 5)
        {
            var res = 1;
            for (var i = 2; i <= howLongStringIs; i++)
                res *= 10;
            return new Random().Next(res, res * 10 - 1).ToString();
        }

        /// <summary>
        /// 
        /// </summary>
        /// <param name="testDirectoryName"></param>
        /// <param name="patternOfNames"></param>
        /// <returns></returns>
        public static int GetTestsQuantityByNames(string testDirectoryName, string patternOfNames = "")
        {
            var path = Path.Combine(FileHelper.GetPathToSolutionRoot(), testDirectoryName);
            var listOfFiles = Directory.GetFiles(path).Where(f => f.EndsWith("feature") && f.Contains(patternOfNames)).ToList();
            return listOfFiles.Count;
        }

        /// <summary>
        /// Encrypts plainText according to given key, initializationVector, padSize.
        /// </summary>
        /// <param name="plainText"></param>
        /// <param name="key"></param>
        /// <param name="initializationVector"></param>
        /// <param name="padSize"></param>
        /// <returns></returns>
        public static string Encrypt(string plainText, string key, string initializationVector, int padSize)
        {
            using var alg = Aes.Create("AES");
            alg.Mode = CipherMode.CBC;
            alg.Padding = PaddingMode.Zeros;
            alg.IV = Encoding.UTF8.GetBytes(initializationVector);
            alg.Key = GetKeyBytes(key);

            var encryptor = alg.CreateEncryptor(alg.Key, alg.IV);
            var src = Encoding.UTF8.GetBytes(AddPadText(plainText, padSize));
            var encrypted = encryptor.TransformFinalBlock(src, 0, src.Length);

            return Convert.ToBase64String(encrypted);
        }

        /// <summary>
        /// Decrypts cipherText according to given key, initializationVector.
        /// </summary>
        /// <param name="cipherText"></param>
        /// <param name="key"></param>
        /// <param name="initializationVector"></param>
        /// <returns></returns>
        public static string Decrypt(string cipherText, string key, string initializationVector)
        {
            using var alg = Aes.Create("AES");
            alg.Mode = CipherMode.CBC; alg.Padding = PaddingMode.Zeros; alg.IV = Encoding.UTF8.GetBytes(initializationVector); alg.Key = GetKeyBytes(key);
            var decryptor = alg.CreateDecryptor(alg.Key, alg.IV);
            var src = Convert.FromBase64String(cipherText);
            var encrypted = decryptor.TransformFinalBlock(src, 0, src.Length);

            return DeletePadText(Encoding.UTF8.GetString(encrypted));
        }

        public static string RemoveTrailingZeros(string value) =>
            value.TrimEnd('0').TrimEnd('.');

        /// <summary>
        /// Gets bytes for key.
        /// </summary>
        /// <param name="key"></param>
        /// <returns></returns>
        private static byte[] GetKeyBytes(string key)
        {
            var keyByte = Convert.FromBase64String(key).ToList();
            while (keyByte.Count < 32)
                keyByte.Add(0);

            return keyByte.ToArray();
        }

        /// <summary>
        /// Adds text with padSize size.
        /// </summary>
        /// <param name="plainText"></param>
        /// <param name="padSize"></param>
        /// <returns></returns>
        private static string AddPadText(string plainText, int padSize)
        {
            var pad = padSize - (plainText.Length % padSize);
            return plainText + new string((char)pad, pad);
        }

        /// <summary>
        /// Deletes text.
        /// </summary>
        /// <param name="plainText"></param>
        /// <returns></returns>
        private static string DeletePadText(string plainText)
        {
            var pad = plainText[^1];
            return pad > plainText.Length
                ? plainText
                : plainText[..^pad];
        }

        /// <summary>
        /// This method splits source dictionary to subdictionaries according to regex patterns and saves them into final dictionary
        /// </summary>
        /// <param name="finalDictionary">Final dictionary after splitting</param>
        /// <param name="sourceDictionary">Source dictionary contains unsplited data</param>
        /// <param name="patternsDictionary">Dictionary contains patterns using for splitting source dictionary</param>
        public static void SplitDictionary(ref Dictionary<string, Dictionary<string, string>> finalDictionary, Dictionary<string, string> sourceDictionary, Dictionary<string, string> patternsDictionary)
        {
            var tempDictionary = new Dictionary<string, string>();
            foreach (var elem in patternsDictionary)
            {
                foreach (var item in sourceDictionary)
                    if (Regex.IsMatch(item.Key, elem.Value))
                    {
                        tempDictionary.Add(item.Key, item.Value);
                    }
                if (tempDictionary.Count > 0)
                {
                    finalDictionary.Add(elem.Key, tempDictionary);
                    tempDictionary = new Dictionary<string, string>();
                }
            }
        }

        public static Dictionary<string, string> GetParamsDictionary(object parameters)
        {
            var dictionary = new Dictionary<string, string>();

            if (parameters is Dictionary<string, string> dict) 
                return dict;

            if (parameters is KeyValuePair<string, string> paramsPair)
            {
                dictionary.Add(paramsPair.Key, paramsPair.Value);
                return dictionary;
            }

            if (parameters is List<KeyValuePair<string, string>> paramsPairs)
            {
                foreach (var pair in paramsPairs)
                    dictionary.Add(pair.Key, pair.Value);
                return dictionary;
            }
            
            if (parameters is string)
            {
                var paramsList = JObject.Parse(parameters as string);
                foreach (var elem in paramsList.Children())
                {
                    var key = elem.Path.ToString().Remove(1).ToUpper() + elem.Path.ToString().Remove(0, 1);
                    var value = elem.Children().FirstOrDefault().ToString();
                    dictionary.Add(key, value);
                }
            }

            return dictionary;
        }

        public static List<string> GetArrayFromJObject(object obj)
        {
            List<string> array = new();
            string keyPattern1 = ":+\"(?<id>[^- ]+-[^- ]+-[^- ]+-[^- ]+-[^- ]+)\"";
            string keyPattern2 = @"(?<id>[^- ]+-[^- ]+-[^- ]+-[^- ]+-[^- ]+)";
            if (obj is Dictionary<string, string> dict) foreach (var elem in dict.Values) array.Add(elem);
            if (obj is JsonToken or JToken or JValue or JRaw)
            {
                var paramsList = JObject.Parse(obj as string);
                foreach (var elem in paramsList.Children()) array.Add(elem.Children().FirstOrDefault().ToString());
            }
            if (obj is string str)
                if (Regex.IsMatch(str, keyPattern1)) array.Add(Regex.Matches(str, keyPattern1)[0].Groups["id"].ToString());
                else
                {
                    var a = Regex.Matches(str, keyPattern2)[0].Groups["id"].ToString();
                    array.Add(a);
                }
            return array.Count > 0 ? array : throw new Exception("This type of object is not dictionary");
        }

        public static IDictionary<string, object> GetPropertiesAsDictionary(object obj)
        {
            if (obj is IDictionary<string, object> objects) return objects;
            var result = new Dictionary<string, object>();
            foreach (var property in obj.GetType().GetProperties())
            {
                if (property.GetValue(obj) == null) continue; var dataMemberAttribute = property.CustomAttributes.FirstOrDefault(i => i.AttributeType == typeof(DataMemberAttribute));
                if (dataMemberAttribute?.NamedArguments != null) result.Add(dataMemberAttribute.NamedArguments[0].TypedValue.Value.ToString(), property.GetValue(obj));
                else result.Add(property.Name, property.GetValue(obj));
            }
            return result;
        }

        public static string GetRegexValue(string[] regexPattern, string sourceString, string groupName)
        {
            foreach (var elem in regexPattern)
            {
                var value = new Regex(elem);
                if (value.IsMatch(sourceString)) return value.Match(sourceString).Groups[groupName].ToString();
            }
            return null;
        }

        public static bool IsResultEqualsToCalculation(int oldValue, OperationType operation, int operationValue, int result)
        {
            var mathOperation = operation switch
            {
                OperationType.Increase => oldValue + operationValue,
                OperationType.Decrease => oldValue - operationValue,
            };
            
            return result == mathOperation;
        }
    }
}
