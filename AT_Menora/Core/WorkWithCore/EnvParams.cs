using System.Xml;
using AT_Menora.HelperProject;

namespace AT_Menora.Core.WorkWithCore
{
    public enum EntityRole
    {
        Admin,
        SuperAdmin,
        BrandAdmin,
        Agent,
        Client,
        Group,
        Channel
    }

    public class EnvParams
    {
        // Names of parameters.
        private const string EnvNameNode = "name";
        private const string UrlNode = "url";
        private const string UserRoleNode = "role";
        private const string UserCredentials = "credentials";

        // Test configurations.
        private static readonly string Env = TestContext.Parameters.Get("env");

        private static XmlNode CurrentEnv { get; }

        static EnvParams()
        {
            var envXml = new XmlDocument();

            // Load config xml.
            try
            {
                var path = Path.Combine(AT_Menora.Core.Constants.Constants.GetPathToSolutionRoot() + AT_Menora.Core.Constants.Constants.EnvironmentConfig);

                envXml.Load(path);
            }
            catch (Exception e)
            {
                throw new FileLoadException($"Problem with loading config xml - {e.Message}");
            }

            // Check if environment has been set.
            if (Env != "default")
            {
                if (Env == null)
                {
                    Logger.Warning("Environment hasn't been set; 'uat' will be used");
                    Env = "uat";
                }

                // Gets XmlElement by name of environment.
                foreach (XmlElement envNode in envXml.DocumentElement)
                {
                    if (!envNode.HasAttribute(EnvNameNode)) continue;

                    if (envNode.GetAttribute(EnvNameNode).Equals(Env))
                        CurrentEnv = envNode;
                }

                if (CurrentEnv == null)
                    throw new ArgumentException($"No environment - {Env}");
            }
        }

        /**************** Methods to provide tests with appropriate environment settings **************************/

        public static string GetDomainUrlByRole(EntityRole roleName)
        {
            foreach (XmlNode role in CurrentEnv.SelectNodes(UserRoleNode))
                if (role.Attributes["name"].Value.Equals(roleName.ToString().ToLower()))
                    return role.SelectSingleNode(UrlNode).InnerText;

            throw new Exception($"No url address due to no role - {roleName}");
        }

        public static (string, string) GetCredentialsByRole(EntityRole roleName)
        {
            foreach (XmlNode role in CurrentEnv.SelectNodes(UserCredentials))
                if (role.Attributes["name"].Value.Equals(AT_Menora.Core.Constants.Constants.GoogleCredentials))
                    return (role.SelectSingleNode("login").InnerText, role.SelectSingleNode("password").InnerText);

            throw new Exception($"No credentials due to no data for {roleName}");
        }

        public static XmlNode GetRoleAsXmlNode(EntityRole roleName)
        {
            foreach (XmlNode role in CurrentEnv.SelectNodes(UserRoleNode))
                if (role.Attributes["name"].Value.Equals(roleName.ToString().ToLower()))
                    return role;

            throw new Exception($"No role - {roleName}");
        }
    }
}