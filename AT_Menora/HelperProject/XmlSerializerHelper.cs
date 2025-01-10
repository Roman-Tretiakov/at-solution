using System.Text;
using System.Xml;
using System.Xml.Serialization;

namespace AT_Menora.HelperProject
{
    public static class XmlSerializerHelper
    {
        /// <summary>
        /// Converts model to XML string.
        /// </summary>
        /// <param name="object"></param>
        /// <param name="indent"></param>
        /// <returns></returns>
        public static string XmlSerializeToString(object @object, bool indent = false)
        {
            var serializer = new XmlSerializer(@object.GetType());
            var sb = new StringBuilder();

            var ns = new XmlSerializerNamespaces();
            ns.Add("", "");

            using (var xmlWriter = XmlWriter.Create(sb, new XmlWriterSettings { Indent = indent })) serializer.Serialize(xmlWriter, @object, ns);

            return sb.ToString();
        }

        /// <summary>
        /// Converts XML string to specified type.
        /// </summary>
        /// <typeparam name="T"></typeparam>
        /// <param name="objectData"></param>
        /// <returns></returns>
        public static T XmlDeserializeFromString<T>(string objectData) => 
            (T)XmlDeserializeFromString(objectData, typeof(T));

        /// <summary>
        /// Converts XML string to specified type.
        /// </summary>
        /// <param name="objectData"></param>
        /// <param name="type"></param>
        /// <returns></returns>
        public static object XmlDeserializeFromString(string objectData, Type type)
        {
            using var reader = new StringReader(objectData);
            return new XmlSerializer(type).Deserialize(reader);
        }
    }
}