using AT_Menora.HelperProject;
using AT_Menora.HelperProject.Context;
using Newtonsoft.Json;
using Newtonsoft.Json.Linq;
using RestSharp;
using System.Collections;
using System.Collections.Concurrent;
using System.Globalization;
using System.Net;
using System.Reflection;
using System.Runtime.Serialization;
using System.Text.RegularExpressions;
using System.Xml.Serialization;
using TechTalk.SpecFlow;
using TechTalk.SpecFlow.Assist;
using DescriptionAttribute = System.ComponentModel.DescriptionAttribute;

namespace AT_Menora.HelperProject
{
    public static class ObjectExtension
    {
        /// <summary>
        /// Determines whether two primitive-type sequences are equal without considering their order.
        /// </summary>
        /// <param name="sequence1"></param>
        /// <param name="sequence2"></param>
        /// <param name="logger"></param>
        /// <returns></returns>
        public static bool SequenceEqualIgnoreOrder<T>(this IEnumerable<T> sequence1, IEnumerable<T> sequence2, bool logger = false) where T : IConvertible
        {
            if (sequence1 is ICollection<T> iList1 && sequence2 is ICollection<T> iList2 && iList1.Count != iList2.Count)
            {
                if (logger)
                    Logger.Warning($"Count of elements in sequences is different! EXPECTED: {iList1.Count} ACTUAL: {iList2.Count}");
                return false;
            }

            var countedItems = new Dictionary<T, int>();

            foreach (var item in sequence1)
                if (countedItems.ContainsKey(item))
                    countedItems[item]++;
                else
                    countedItems.Add(item, 1);

            foreach (var item in sequence2)
                if (countedItems.ContainsKey(item))
                    countedItems[item]--;
                else
                    return false;

            return countedItems.Values.All(count => count == 0);
        }

        /// <summary>
        /// Invokes generic method.
        /// </summary>
        /// <typeparam name="TInstance"></typeparam>
        /// <param name="instance"></param>
        /// <param name="methodName"></param>
        /// <param name="parameters"></param>
        /// <param name="genericTypes"></param>
        /// <returns></returns>
        public static object InvokeGenericMethod<TInstance>(this TInstance instance, string methodName,
                                                          object[] parameters, params Type[] genericTypes)
        {
            var methodInfo = typeof(TInstance).GetMethod(methodName)?.MakeGenericMethod(genericTypes);
            var result = methodInfo?.Invoke(instance, parameters);

            return result;
        }

        /// <summary>
        /// Finds old value in source and replaces it to new value.
        /// </summary>
        /// <typeparam name="T"></typeparam>
        /// <param name="source"></param>
        /// <param name="oldValue"></param>
        /// <param name="newValue"></param>
        /// <returns></returns>
        /// <exception cref="ArgumentNullException"></exception>
        public static int Replace<T>(this IList<T> source, T oldValue, T newValue)
        {
            if (source.IsNull())
                throw new ArgumentNullException(nameof(source));

            var index = source.IndexOf(oldValue);

            if (index != -1)
                source[index] = newValue;

            return index;
        }

        /// <summary>
        /// Encodes string data.
        /// </summary>
        /// <param name="data"></param>
        /// <returns></returns>
        public static string EncodeString(this string data)
        {
            var charClass = $"0-9a-zA-Z{Regex.Escape("-_.!~*'()")}";
            return Regex.Replace(data, $"[^{charClass}]", EncodeEvaluator);
        }

        /// <summary>
        /// Checks does property with name exist in object.
        /// </summary>
        /// <param name="obj"></param>
        /// <param name="name"></param>
        /// <returns></returns>
        public static bool DoesPropertyExistGeneric(dynamic obj, string name)
        {
            if (obj == null) return false;
            switch (obj)
            {
                case RestResponse val when val.ContentLength > 0:
                    return DoesPropertyExistGeneric(JsonConvert.DeserializeObject(val.Content), name);
                case JObject val:
                    return val[name] != null;
                case IDictionary<string, object> val:
                    return val.ContainsKey(name);
                case var val:
                    try
                    {
                        return val.GetType().GetRuntimeProperty(name) != null;
                    }
                    catch
                    {
                        return val.GetType().GetProperty(name) != null;
                    }
            }
        }

        /// <summary>
        /// Defines if object value is Null.
        /// </summary>
        /// <typeparam name="T"></typeparam>
        /// <param name="obj"></param>
        /// <returns></returns>
        public static bool IsNull<T>(this T obj) =>
            obj == null;

        /// <summary>
        /// Defines if string is empty.
        /// </summary>
        /// <param name="data"></param>
        /// <returns></returns>
        public static bool IsEmpty(this string data) =>
            data == string.Empty;

        /// <summary>
        /// Defines if string is null or empty.
        /// </summary>
        /// <param name="data"></param>
        /// <returns></returns>
        public static bool IsNullOrEmpty(this string data) =>
            string.IsNullOrEmpty(data);

        /// <summary>
        /// Finds value in object and tries to convert it to string.
        /// </summary>
        /// <param name="obj"></param>
        /// <param name="name"></param>
        /// <returns></returns>
        public static string GetPropertyAsStringIfExists(dynamic obj, string name)
        {
            if (DoesPropertyExistGeneric(obj, name))
                switch (obj)
                {
                    case RestResponse val when val.ContentLength > 0:
                        return GetPropertyAsStringIfExists(JsonConvert.DeserializeObject(val.Content), name);
                    case JObject val:
                        return val[name].ToString();
                    case IDictionary<string, object> val when val.TryGetValue(name, out var res):
                        return res.ToString();
                    default:
                        try
                        {
                            return obj.GetType().GetRuntimeProperty(name)?.GetValue(obj).ToString();
                        }
                        catch
                        {
                            return obj.GetType().GetProperty(name).GetValue(obj, null).ToString();
                        }
                }

            return null;
        }

        public static object GetPropertyValue(this object obj, string propertyName)
        {
            var propertyInfo = obj.GetType().GetProperty(propertyName, BindingFlags.Public | BindingFlags.Instance);

            if (propertyInfo != null)
            {
                // Return the value of the property
                return propertyInfo.GetValue(obj);
            }

            // Return throw an exception if property not found
            throw new ArgumentException($"Property '{propertyName}' does not exist on type '{obj.GetType().Name}'. "); ;
        }

        private static readonly HttpStatusCode[] _positiveResponse =
        {
            HttpStatusCode.OK, HttpStatusCode.Created, HttpStatusCode.Accepted,
            HttpStatusCode.PartialContent, HttpStatusCode.NonAuthoritativeInformation,
            HttpStatusCode.NoContent, HttpStatusCode.ResetContent
        };

        /// <summary>
        /// Analyzes Rest response.
        /// Saves response with error to ScenarioDictionary.Current["responseError"].
        /// </summary>
        /// <param name="response"></param>
        public static void AnalyzeResponse(this RestResponse response)
        {
            if (_positiveResponse.All(i => !i.Equals(response.StatusCode)))
            {
                ScenarioDictionary.Current["responseError"] = response;
                try
                {
                    throw new Exception(response.ErrorMessage.IsNull() ? response.Content : response.ConvertToJObject()["message"]?.ToString());
                }
                catch (JsonReaderException)
                {
                    throw new Exception(response.Content);
                }
            }
        }

        /// <summary>
        /// Deserializes json response to any type.
        /// </summary>
        /// <typeparam name="T">Any type for deserializing.</typeparam>
        /// <param name="response"></param>
        /// <returns></returns>
        public static T JsonDeserialize<T>(this RestResponse response) =>
            JsonConvert.DeserializeObject<T>(response.Content);

        /// <summary>
        /// Deserializes xml response to any type.
        /// </summary>
        /// <typeparam name="T">Any type for deserializing.</typeparam>
        /// <param name="response"></param>
        /// <returns></returns>
        public static T XmlDeserialize<T>(this RestResponse response)
        {
            var serializer = new XmlSerializer(typeof(T));

            using var reader = new StringReader(response.Content);
            var result = (T)serializer.Deserialize(reader);

            return result;
        }

        /// <summary>
        /// Extracts cookie by "name" from response.
        /// </summary>
        /// <param name="response"></param>
        /// <param name="field">"Name" of cookie.</param>
        /// <returns></returns>
        public static Cookie ExtractCookie(this RestResponse response, string field) =>
            (from c in response.Cookies.Cast<Cookie>()
             where c.Name.Equals(field)
             select new Cookie(c.Name, c.Value, c.Path, c.Domain)).FirstOrDefault();

        /// <summary>
        /// Converts response to JObject.
        /// </summary>
        /// <param name="response"></param>
        /// <returns></returns>
        public static JObject ConvertToJObject(this RestResponse response) =>
            response.JsonDeserialize<JObject>();

        /// <summary>
        /// Returns object properties as dictionary.
        /// </summary>
        /// <param name="obj"></param>
        /// <returns></returns>
        public static IDictionary<string, object> GetPropertiesAsDictionary(this object obj)
        {
            if (obj is IDictionary<string, object> objects)
                return objects;

            var result = new Dictionary<string, object>();

            foreach (var property in obj.GetType().GetProperties())
            {
                if (property.GetValue(obj) == null) continue;

                var dataMemberAttribute = property.CustomAttributes.FirstOrDefault(
                    i => i.AttributeType == typeof(DataMemberAttribute));

                if (dataMemberAttribute?.NamedArguments != null)
                    result.Add(dataMemberAttribute.NamedArguments[0].TypedValue.Value.ToString(),
                        property.GetValue(obj));
                else
                    result.Add(property.Name, property.GetValue(obj));
            }

            return result;
        }

        /// <summary>
        /// Returns object properties as a string dictionary.
        /// </summary>
        /// <param name="obj"></param>
        /// <returns></returns>
        public static IDictionary<string, string> GetPropertiesAsStringDictionary(this object obj)
        {
            if (obj is IDictionary<string, string> objects)
                return objects;

            var result = new Dictionary<string, string>();

            foreach (var property in obj.GetType().GetProperties())
            {
                if (property.GetValue(obj).IsNull()) continue;

                var dataMemberAttribute = property.CustomAttributes.FirstOrDefault(
                    i => i.AttributeType == typeof(DataMemberAttribute));

                result.Add(dataMemberAttribute?.NamedArguments != null
                        ? dataMemberAttribute.NamedArguments[0].TypedValue.Value.ToString()
                        : property.Name,
                    property.GetValue(obj)?.ToString());
            }

            return result;
        }

        /// <summary>
        /// Converts object to dictionary.
        /// </summary>
        /// <param name="object"></param>
        /// <returns></returns>
        public static IDictionary<string, object> ToDictionary(this JObject @object)
        {
            var result = @object.ToObject<Dictionary<string, object>>();

            var jObjectKeys = (from r in result
                               let key = r.Key
                               let value = r.Value
                               where value.GetType() == typeof(JObject)
                               select key).ToList();

            var jArrayKeys = (from r in result
                              let key = r.Key
                              let value = r.Value
                              where value.GetType() == typeof(JArray)
                              select key).ToList();

            jArrayKeys.ForEach(key => result[key] = ((JArray)result[key]).Values().Select(x => ((JValue)x).Value).ToArray());
            jObjectKeys.ForEach(key => result[key] = (result[key] as JObject).ToDictionary());

            return result;
        }

        /// <summary>
        /// Adds a key/value pair to the System.Collections.Concurrent.ConcurrentDictionary`2 
        /// if the key does not already exist, or updates a key/value pair in the System.Collections.Concurrent.ConcurrentDictionary`2
        /// by using the specified function if the key already exists.
        /// </summary>
        /// <typeparam name="TK"></typeparam>
        /// <typeparam name="TV"></typeparam>
        /// <param name="dictionary"></param>
        /// <param name="key">The key to be added or whose value should be updated.</param>
        /// <param name="value">The value to be added for an absent key.</param>
        public static void AddOrUpdate<TK, TV>(this ConcurrentDictionary<TK, TV> dictionary, TK key, TV value) =>
            dictionary.AddOrUpdate(key, value, (_, _) => value);

        /// <summary>
        /// Gets value from dictionary by key.
        /// </summary>
        /// <typeparam name="T"></typeparam>
        /// <param name="dictionary"></param>
        /// <param name="key"></param>
        /// <returns></returns>
        public static T Get<T>(this ConcurrentDictionary<string, object> dictionary, string key) => (T)dictionary[key];

        /// <summary>
        /// Adds elements from toAdd to source.
        /// </summary>
        /// <typeparam name="T"></typeparam>
        /// <param name="source"></param>
        /// <param name="toAdd"></param>
        public static void AddRange<T>(this ConcurrentBag<T> source, IEnumerable<T> toAdd)
        {
            foreach (var element in toAdd)
                source.Add(element);
        }

        /// <summary>
        /// Adds parameter with name parameterName and value to data.
        /// </summary>
        /// <typeparam name="T"></typeparam>
        /// <param name="data"></param>
        /// <param name="parameterName"></param>
        /// <param name="value"></param>
        /// <returns></returns>
        public static T AddParameter<T>(this T data, string parameterName, object value)
        {
            foreach (var property in data.GetType().GetProperties())
                if (property.Name.ToLower().Equals(parameterName.ToLower()))
                    if (property.PropertyType.IsEnum)
                        property.SetValue(data, Enum.Parse(property.PropertyType, value.ToString()));
                    else if (property.PropertyType.Name == "Guid")
                        property.SetValue(data, Guid.Parse(value.ToString()));
                    else
                    {
                        var type = Nullable.GetUnderlyingType(property.PropertyType) ?? property.PropertyType;
                        var safeValue = value.IsNull() ? null : Convert.ChangeType(value, type);

                        property.SetValue(data, safeValue);
                    }

            return data;
        }

        /// <summary>
        /// Converts parameter in object to string.
        /// </summary>
        /// <typeparam name="T"></typeparam>
        /// <param name="data"></param>
        /// <param name="parameterName"></param>
        /// <returns></returns>
        public static string GetParameterAsString<T>(this T data, string parameterName) =>
            data.GetParameterAsObject(parameterName)?.ToString();

        /// <summary>
        /// Tries to get parameter with name parameterName in data and saves it to parameterValue.
        /// </summary>
        /// <typeparam name="T"></typeparam>
        /// <param name="data"></param>
        /// <param name="parameterName"></param>
        /// <param name="parameterValue"></param>
        /// <returns></returns>
        public static bool TryGetParameterAsString<T>(this T data, string parameterName, out string parameterValue)
        {
            var parameter = data.GetParameterAsObject(parameterName);
            var isParameterNull = parameter.IsNull();

            parameterValue = isParameterNull
                ? null
                : parameter.ToString();

            return !isParameterNull;
        }

        /// <summary>
        /// Converts parameter of one object to a separate object.
        /// </summary>
        /// <typeparam name="T"></typeparam>
        /// <param name="data"></param>
        /// <param name="parameterName"></param>
        /// <returns></returns>
        public static object GetParameterAsObject<T>(this T data, string parameterName) =>
            data.GetType().GetProperties().FirstOrDefault(x => x.Name.ToLower().Equals(parameterName.ToLower()))?.GetValue(data);

        /// <summary>
        /// Checks if given parameter exists in object.
        /// </summary>
        /// <typeparam name="T"></typeparam>
        /// <param name="data"></param>
        /// <param name="parameterName"></param>
        /// <returns></returns>
        public static bool DoesParameterExist<T>(this T data, string parameterName) =>
            data.GetType().GetProperties().Any(property => property.Name == parameterName && property.GetValue(data) != null);

        /// <summary>
        /// Checks if variable is double.
        /// </summary>
        /// <param name="candidate"></param>
        /// <returns></returns>
        public static bool IsDouble(this string candidate) =>
            !string.IsNullOrEmpty(candidate) && double.TryParse(candidate, out _);

        /// <summary>
        /// Checks if string is double.
        /// </summary>
        /// <param name="value"></param>
        /// <returns></returns>
        public static bool IsStringDouble(this string value)
        {
            try
            {
                _ = value.ToCharArray().Single(v => v.Equals('.'));
                return true;
            }
            catch
            {
                return value.Contains(',');
            }
        }

        /// <summary>
        /// Updates first char in string to same char but in lower case.
        /// </summary>
        /// <param name="str"></param>
        /// <returns></returns>
        public static string FirstCharToLowerCase(this string str) =>
             char.ToLower(str[0]) + str[1..];

        /// <summary>
        /// Updates first char in string to same char but in upper case.
        /// </summary>
        /// <param name="str"></param>
        /// <returns></returns>
        public static string FirstCharToUpperCase(this string str) =>
            char.ToUpper(str[0]) + str[1..];

        /// <summary>
        /// Compares two numbers of type double, with error with delta.
        /// </summary>
        /// <param name="obj1">First number to compare.</param>
        /// <param name="obj2">Second number to compare.</param>
        /// <param name="delta">Precision in percentages of the first number.</param>
        /// <returns>Comparison result (true/false).</returns>
        public static bool EqualsDouble(this string obj1, string obj2, double delta)
        {
            if (obj1.IsDouble() && obj2.IsDouble())
                return SupportMethods.EqualsDouble(obj1, obj2, delta);

            return obj1.Equals(obj2);
        }

        /// <summary>
        /// Compares two numbers of type double, with error with delta.
        /// </summary>
        /// <param name="obj1">First number to compare.</param>
        /// <param name="obj2">Second number to compare.</param>
        /// <param name="delta">Precision in percentages of the first number.</param>
        /// <returns>Comparison result (true/false).</returns>
        public static bool EqualsDouble(this double obj1, double obj2, double delta) =>
            SupportMethods.EqualsDouble(obj1, obj2, delta);

        /// <summary>
        /// Compares two numbers of type int, with error with delta.
        /// </summary>
        /// <param name="x"></param>
        /// <param name="y"></param>
        /// <param name="delta"></param>
        /// <returns></returns>
        public static bool EqualsInt(this int x, int y, int delta) =>
            SupportMethods.EqualsInt(x, y, delta);

        /// <summary>
        /// Compares two strings if convertible to double.
        /// </summary>
        /// <param name="obj1"></param>
        /// <param name="obj2"></param>
        /// <returns></returns>
        public static bool EqualsDouble(this string obj1, string obj2)
        {
            if (obj1.IsDouble() && obj2.IsDouble())
                return SupportMethods.EqualsDouble(obj1, obj2);
            return obj1.Equals(obj2);
        }

        /// <summary>
        /// Compares two numbers of type string as double, with error in percentages.
        /// </summary>
        /// <param name="obj1">First number to compare.</param>
        /// <param name="obj2">Precision in percentages of the first number.</param>
        /// <returns>Comparison result (true/false).</returns>
        public static bool EqualsDouble(this double obj1, double obj2) =>
            SupportMethods.EqualsDouble(obj1, obj2);

        /// <summary>
        /// Adds two string values with parsing to double.
        /// </summary>
        /// <param name="obj1"></param>
        /// <param name="obj2"></param>
        /// <returns></returns>
        public static string AddAsDouble(this string obj1, string obj2) =>
            (double.Parse(obj1) + double.Parse(obj2)).ToString(CultureInfo.InvariantCulture);

        /// <summary>
        /// Subtracts two string values with parsing to double.
        /// </summary>
        /// <param name="obj1"></param>
        /// <param name="obj2"></param>
        /// <returns></returns>
        public static string SubtractAsDouble(this string obj1, string obj2) =>
            (double.Parse(obj1) - double.Parse(obj2)).ToString(CultureInfo.InvariantCulture);

        /// <summary>
        /// Compares two Dates with their given difference.
        /// </summary>
        /// <param name="date1"></param>
        /// <param name="date2"></param>
        /// <param name="deltaInSeconds">difference for comparing dates</param>
        /// <returns></returns>
        public static bool EqualsDateTime(this DateTime date1, DateTime date2, long deltaInSeconds = 0)
        {
            var deltaInTicks = deltaInSeconds * TimeSpan.TicksPerSecond;

            return Math.Abs(date1.Ticks - date2.Ticks) <= deltaInTicks;
        }

        /// <summary>
        /// Compares dates from string with difference.
        /// </summary>
        /// <param name="date1"></param>
        /// <param name="date2"></param>
        /// <param name="deltaInSeconds">difference in seconds</param>
        /// <returns></returns>
        public static bool EqualsDateTime(this string date1, string date2, long deltaInSeconds = 0) =>
            DateTime.Parse(date1).EqualsDateTime(DateTime.Parse(date2), deltaInSeconds);

        /// <summary>
        /// Converts table to array.
        /// </summary>
        /// <param name="table"></param>
        /// <returns></returns>
        public static string[][] ToArray(this Table table)
        {
            var result = new List<string[]> { table.Header.ToArray() };
            result.AddRange(table.Rows.Select(row => row.Values.ToArray()));
            return result.ToArray();
        }

        /// <summary>
        /// Converts source to pairs item with index.
        /// </summary>
        /// <typeparam name="T"></typeparam>
        /// <param name="source"></param>
        /// <returns></returns>
        public static IEnumerable<(T item, int index)> WithIndex<T>(this IEnumerable<T> source) =>
            source.Select((item, index) => (item, index));

        /// <summary>
        /// Creates copy of a model. 
        /// </summary>
        /// <typeparam name="T"></typeparam>
        /// <param name="modelThatBeCopied"></param>
        /// <returns></returns>
        public static T Clone<T>(this T modelThatBeCopied)
        {
            var newObject = (T)Activator.CreateInstance(modelThatBeCopied.GetType());

            foreach (var originalProp in modelThatBeCopied.GetType().GetProperties())
                originalProp.SetValue(newObject, originalProp.GetValue(modelThatBeCopied));

            return newObject;
        }

        /// <summary>
        /// Compares two enumerable models.
        /// </summary>
        /// <typeparam name="T"></typeparam>
        /// <param name="expectedListModel"></param>
        /// <param name="actualListModel"></param>
        /// <param name="logger"></param>
        /// <returns></returns>
        public static bool CompareIEnumerableModels<T>(this IEnumerable<T> expectedListModel, IEnumerable<T> actualListModel, bool logger = false)
        {
            if (expectedListModel is ICollection<T> iList1 && actualListModel is ICollection<T> iList2 &&
                iList1.Count != iList2.Count)
            {
                if (logger)
                    Logger.Warning($"Count of elements in models sequences is different! EXPECTED: {iList1.Count} ACTUAL: {iList2.Count}");
                return false;
            }

            var copyExpectedList = new List<T>(expectedListModel);
            var copyActualList = new List<T>(actualListModel);

            while (copyActualList.Count != 0)
            {
                var allChecked = false;
                for (var i = 0; i < copyExpectedList.Count; i++)
                {
                    if (copyExpectedList[i].CompareModels(copyActualList[0], logger))
                    {
                        copyExpectedList.Remove(copyExpectedList[i]);
                        copyActualList.Remove(copyActualList[0]);
                        break;
                    }
                    if (i == copyExpectedList.Count - 1)
                        allChecked = true;
                }

                if (allChecked) return false;
            }

            return true;
        }

        /// <summary>
        /// Compares two models.
        /// </summary>
        /// <typeparam name="T"></typeparam>
        /// <param name="expectedModel"></param>
        /// <param name="actualModel"></param>
        /// <param name="logger">Default value is true.</param>
        /// <param name="deltaInSeconds">Default value is 120 sec/2 min.</param>
        /// <returns></returns>
        public static bool CompareModels<T>(this T expectedModel, T actualModel, bool logger = true, int deltaInSeconds = 120)
        {
            var expectedDataAsDictionary = expectedModel.GetPropertiesAsDictionary();
            var modelForCompare = actualModel is IDictionary<string, object> actualModelAsDictionary
                ? actualModelAsDictionary.ToDictionary(x => x.Key, x => x.Value) as object
                : actualModel.Clone();
            var actualDataAsDictionary = modelForCompare.GetPropertiesAsDictionary();
            var isPropertyPresent = true;

            foreach (var prop in expectedDataAsDictionary)
                if (prop.Value.ToString() != "" && !actualDataAsDictionary.ContainsKey(prop.Key))
                {
                    if (logger)
                        Logger.Warning($"Comparing the models failed! REASON: Property {prop.Key} Absent in actual model!");
                    isPropertyPresent = false;
                }

            foreach (var key in actualDataAsDictionary.Keys)
                if (!expectedDataAsDictionary.ContainsKey(key))
                    modelForCompare.AddParameter(key, null);

            foreach (var prop in expectedDataAsDictionary)
                if (prop.Value.Equals("") && !actualDataAsDictionary.ContainsKey(prop.Key))
                    modelForCompare.AddParameter(prop.Key, "");

            return expectedModel.Equals(modelForCompare, logger, deltaInSeconds) && isPropertyPresent;
        }

        /// <summary>
        /// Converts table to list of dictionaries.
        /// </summary>
        /// <param name="table"></param>
        /// <returns></returns>
        public static List<IDictionary<string, object>> ToListOfDictionary(this Table table)
        {
            var headerAsList = table.Header.ToList();
            return table.Rows.Select(row => headerAsList.ToDictionary<string, string, object>(header => header, header => row[header]))
                        .Cast<IDictionary<string, object>>().ToList();
        }

        /// <summary>
        /// Converts data from table to model instance.
        /// </summary>
        /// <typeparam name="T"></typeparam>
        /// <param name="table"></param>
        /// <returns></returns>
        public static T BuildInstance<T>(this Table table)
        {
            var tableData = table.CreateInstance<T>();
            var infoBlocks = table.Header.Where(x => x.Contains('.') || x.EndsWith("[]")).
                ToDictionary(header => header, header => table.Rows[0][header]);

            foreach (var infoBlock in infoBlocks)
            {
                var splitKey = infoBlock.Key.Split('.');
                object newInstance = null;
                object objectOfLastNesting = null;

                // Create tree of objects.
                for (var j = 0; j < splitKey.Length - 1; j++)
                    if (j == 0)
                        objectOfLastNesting = newInstance = CreateInstanceInObject(tableData, splitKey[0]);
                    else
                        objectOfLastNesting = CreateInstanceInObject(objectOfLastNesting, splitKey[j]);

                // Add parameter to tree of objects.
                if (splitKey.Last().EndsWith("[]"))
                {
                    var propertyName = splitKey.Last().Replace("[]", "");
                    CreateInstanceInObjectViaJsonConvert(splitKey.Length > 1 ? objectOfLastNesting : tableData, propertyName, infoBlock.Value);
                }
                else
                    objectOfLastNesting.AddParameter(splitKey.Last(), infoBlock.Value);

                //Add tree of objects to table data.
                if (newInstance != null)
                    tableData.AddParameter(splitKey[0], newInstance);
            }

            return tableData;
        }

        /// <summary>
        /// Converts data from table to model instance.
        /// </summary>
        /// <typeparam name="T"></typeparam>
        /// <param name="table"></param>
        /// <returns></returns>
        public static List<T> BuildSet<T>(this Table table)
        {
            var listOfTableData = new List<T>();
            var headerAsArray = table.Header.ToArray();

            foreach (var row in table.Rows)
            {
                var newTable = new Table(headerAsArray);
                newTable.AddRow(row);
                listOfTableData.Add(newTable.BuildInstance<T>());
            }

            return listOfTableData;
        }

        /// <summary>
        /// Removes column with name nameOfColumn in table. 
        /// </summary>
        /// <param name="table"></param>
        /// <param name="nameOfColumn"></param>
        /// <returns></returns>
        public static Table RemoveColumnFromTable(this Table table, string nameOfColumn)
        {
            var tableHeaders = table.Header.ToList();
            tableHeaders.Remove(nameOfColumn);

            var newTable = new Table(tableHeaders.ToArray());

            foreach (var row in table.Rows)
                newTable.AddRow(tableHeaders.Select(tableHeader => row[tableHeader]).ToArray());

            return newTable;
        }

        /// <summary>
        /// Receives two strings for comparing with delta, the delta is used for time and numbers.
        /// </summary>
        /// <param name="actual"></param>
        /// <param name="expected"></param>
        /// <param name="deltaInSeconds">Delta for time.</param>
        /// <param name="deltaForNumbers">Delta for numbers.</param>
        /// <returns></returns>
        public static bool CompareStringWithDelta(this string actual, string expected, int deltaInSeconds = 60, int deltaForNumbers = 1)
        {
            if (DateTime.TryParse(expected, out _) && DateTime.TryParse(actual, out _))
                return actual.EqualsDateTime(expected, deltaInSeconds);

            if (expected.IsStringDouble() && actual.IsStringDouble()
                                          && double.TryParse(expected, out var expectedDouble)
                                          && double.TryParse(actual, out var actualDouble))
                return expectedDouble.EqualsDouble(actualDouble, deltaForNumbers);

            return actual.Equals(expected);
        }

        /// <summary>
        /// Fills required empty fields in model.
        /// </summary>
        /// <param name="source"></param>
        /// <param name="fillFieldInstruction"></param>
        public static void FillRequiredFields(this object source, Action<object, PropertyInfo, ValueAttribute> fillFieldInstruction)
        {
            var allProperties = source.GetType().GetProperties();

            foreach (var property in allProperties)
            {
                var attribute = property.GetCustomAttributes<ValueAttribute>().FirstOrDefault();
                if (attribute.IsNull())
                    continue;

                if (attribute.Type.Equals("Nesting"))
                    source.GetPropertiesAsDictionary()[property.Name].FillRequiredFields(fillFieldInstruction);
                else
                    fillFieldInstruction(source, property, attribute);
            }
        }

        /// <summary>
        /// Gets Enum value by its Description Attribute.
        /// </summary>
        /// <typeparam name="T"></typeparam>
        /// <param name="description"></param>
        /// <returns></returns>
        public static T GetEnumFromDescription<T>(string description) where T : Enum
        {
            foreach (var field in typeof(T).GetFields())
                if (Attribute.GetCustomAttribute(field, typeof(DescriptionAttribute)) is DescriptionAttribute attribute && attribute.Description == description)
                    return (T)field.GetValue(null);

            throw new ArgumentException("Description does not exist in Enum.", description);
        }

        /// <summary>
        /// Creates instance object.
        /// </summary>
        /// <param name="obj"></param>
        /// <param name="nameOfProperty"></param>
        /// <returns></returns>
        private static object CreateInstanceInObject(object obj, string nameOfProperty)
        {
            var instance = obj.GetParameterAsObject(nameOfProperty);

            if (instance.IsNull())
            {
                var propertyType = obj.GetType().GetProperties().First(x => string
                    .Equals(x.Name, nameOfProperty, StringComparison.CurrentCultureIgnoreCase)).PropertyType;
                instance = Activator.CreateInstance(propertyType);
                obj.AddParameter(nameOfProperty, instance);
            }

            return instance;
        }

        /// <summary>
        /// Creates object instance in json format.
        /// </summary>
        /// <param name="obj"></param>
        /// <param name="nameOfProperty"></param>
        /// <param name="value"></param>
        private static void CreateInstanceInObjectViaJsonConvert(object obj, string nameOfProperty, string value)
        {
            var propertyType = obj.GetType().GetProperties().First(x => string
                .Equals(x.Name, nameOfProperty, StringComparison.CurrentCultureIgnoreCase)).PropertyType;
            var newInstance = JsonConvert.DeserializeObject(value, propertyType);
            obj.AddParameter(nameOfProperty, newInstance);
        }

        /// <summary>
        /// Checks that two objects are equal to each other.
        /// </summary>
        /// <typeparam name="T"></typeparam>
        /// <param name="expectedData"></param>
        /// <param name="actualData"></param>
        /// <param name="logger"></param>
        /// <param name="deltaInSeconds"></param>
        /// <returns></returns>
        private static bool Equals<T>(this T expectedData, T actualData, bool logger, int deltaInSeconds)
        {
            var allExpData = expectedData.GetPropertiesAsDictionary();
            var allResults = true;

            foreach (var expData in allExpData)
            {
                if (!actualData.DoesParameterExist(expData.Key)) continue;

                var actualGenericList = actualData.GetParameterAsObject(expData.Key);

                if (TryGetListType(expData.Value, out var elementsType) && TryGetListType(actualGenericList, out _))
                {
                    var method = elementsType.BaseType != null && !elementsType.Name.Equals("String") && !elementsType.BaseType.Name.Equals("ValueType")
                        ? typeof(ObjectExtension).GetMethod(nameof(CompareIEnumerableModels))
                        : typeof(ObjectExtension).GetMethod(nameof(SequenceEqualIgnoreOrder));
                    var generic = method!.MakeGenericMethod(elementsType);
                    allResults &= (bool)generic.Invoke(null, new[] { expData.Value, actualGenericList, logger });
                    continue;
                }

                var actData = actualData.GetParameterAsString(expData.Key);
                var expectData = expData.Value.ToString();

                if (expectData.IsStringDouble() && actData.IsStringDouble() && double.TryParse(expectData, out var expectedDouble) && double.TryParse(actData, out var actualDouble))
                {
                    if (!expectedDouble.EqualsDouble(actualDouble, 1))
                    {
                        allResults = false;
                        if (logger)
                            Logger.Warning($"Double value with key {expData.Key} is different! EXPECTED: {expectedDouble} ACTUAL: {actualDouble}");
                    }
                }
                else if (DateTime.TryParse(expectData, out _) && DateTime.TryParse(actData, out _))
                {
                    if (!actData.EqualsDateTime(expectData, deltaInSeconds))
                    {
                        allResults = false;
                        if (logger)
                            Logger.Warning($"Date Time value with key {expData.Key} is different! EXPECTED: {expectData} ACTUAL: {actData}");
                    }
                }
                else
                {
                    if (!actData.Equals(expectData))
                    {
                        allResults = false;
                        if (logger)
                            Logger.Warning($"Value with key {expData.Key} is different! EXPECTED: {expectData} ACTUAL: {actData}");
                    }
                }
            }

            if (logger)
                Logger.Warning($"Comparing the models is finished! Result is {allResults}!");

            return allResults;
        }

        /// <summary>
        /// Checks if object is List and gets it type; 
        /// </summary>
        /// <param name="value"></param>
        /// <param name="listType"></param>
        /// <returns></returns>
        public static bool TryGetListType(object value, out Type listType)
        {
            listType = null;

            if (value.IsNull())
                return false;

            var valueType = value.GetType();
            var result = value is IList && valueType.IsGenericType &&
                         valueType.GetGenericTypeDefinition().IsAssignableFrom(typeof(List<>));
            if (result)
                listType = valueType.GetGenericArguments()[0];

            return result;
        }

        public static List<string> ConvertTableToListOfJson(this Table table)
        {
            var allColumnHeaders = table.Header.ToList();
            var listOfJsons = new List<string>();

            foreach (var row in table.Rows)
            {
                var allValues = row.Values.ToList();
                var jsonString = "";

                for (var i = 0; i < allColumnHeaders.Count; i++)
                    jsonString += $"\"{allColumnHeaders[i]}\":\"{allValues[i]}\",";

                jsonString = $"{{{jsonString.TrimEnd(',')}}}";

                listOfJsons.Add(jsonString);
            }

            return listOfJsons;
        }

        public static bool IsValidJson(this string input)
        {
            input = input.Trim();
            if (input.StartsWith("{") && input.EndsWith("}") || input.StartsWith("[") && input.EndsWith("]"))
                try
                {
                    var obj = JToken.Parse(input);
                    return true;
                }
                catch (Exception ex)
                {
                    Console.WriteLine(ex.ToString());
                }
            return false;
        }

        /// <summary>
        /// Encodes match.
        /// </summary>
        /// <param name="match"></param>
        /// <returns></returns>
        private static string EncodeEvaluator(Match match) =>
            match.Value == " " ? "-" : $"%{Convert.ToInt32(match.Value[0]):X2}";

        /// <summary>
        /// This method try parse string with whitespace(s) to specified enum.
        /// Returns true and enum value as out variable if success, otherwise false and default value of T.  
        /// </summary>
        /// <typeparam name="T">Enum type</typeparam>
        /// <param name="value">String which needs to parse to enum</param>
        /// <param name="result">Parsed string</param>
        /// <returns></returns>
        /// <exception cref="ArgumentException"></exception>
        public static bool TryParseStringWithSpacesToEnum<T>(this string value, out T result) where T : struct, Enum
        {
            // Check if T is Enum
            if (!typeof(T).IsEnum)
            {
                throw new ArgumentException($"{nameof(T)} is not an enum type");
            }

            string finalStr = null;

            // Split value by bs in lower case
            var enumValues = value.ToLower().Split(' ');

            // Parse each part of string array to one enum value  
            foreach (string strPart in enumValues)
            {
                var subString = char.ToUpper(strPart[0]) + strPart[1..];

                finalStr += subString;
            }

            if (Enum.TryParse(finalStr, out T parsedEnumValue))
            {
                result = parsedEnumValue;
                return true;
            }

            // if parse to enum is failed
            result = default;
            return false;
        }
    }

    [AttributeUsage(AttributeTargets.Property)]
    public class ValueAttribute : Attribute
    {
        public string Type { get; set; }
        public string Parameter { get; set; }
        public string Modifier { get; set; }

        public ValueAttribute(string type, string parameter, string modifier = null)
        {
            Type = type;
            Parameter = parameter;
            Modifier = modifier;
        }

        public ValueAttribute(string type)
        {
            Type = type;
        }
    }
}