using AT_Menora.HelperProject;

namespace AT_Menora.Core.Constants
{
    public static class Constants
    {
        #region Global

        public static readonly int Timeout = int.Parse(TestContext.Parameters.Get("timeout", "0")) / 1000;

        public const string EnvironmentConfig = @"\environments.xml";
        public const string DefaultSettingsConfig = @"\DefaultSettings.xml";

        #endregion

        #region Constants for work with local DB

        public static string ConnectionStringToCopiesLocalDb(string dbName) =>
            GetPathToSolutionRoot() + $"\\ATFramework\\bin\\Debug\\net6.0\\LocalsDB\\{dbName}DB.mdf";

        public static string ConnectionStringToSourceLocalDb(string dbName) =>
            GetPathToSolutionRoot() + $"\\ATFramework\\LocalsDB\\{dbName}DB.mdf";

        public static string GetPathToSolutionRoot()
        {
            var path = FileHelper.GetPathToSolutionRoot();
            while (!Directory.GetFiles(path, "*.sln", SearchOption.TopDirectoryOnly).Any()) ;

            return path;
        }

        #endregion

        #region TestEntityNames

        public const string UserRole = "roleName";

        #endregion

        #region Cookies

        public const string AccessToken = "accessToken";

        #endregion
    }
}