using AT_Menora.HelperProject;

namespace AT_Menora.Core.Constants
{
    public static class Constants
    {
        #region Global

        public static readonly int Timeout = int.Parse(TestContext.Parameters.Get("timeout", "0")) / 1000;

        public const string EnvironmentConfig = @"\environments.xml";
        public const string DefaultSettingsConfig = @"\DefaultSettings.xml";
        public const string DefaultPassword = "12345Qwe@";
        public const string NameFolderForUpload = "Resources";
        public const string NameFolderWithGeneratedTokens = "Tokens";

        public const string AgentStartPage = "/conversations/all";

        #endregion

        #region Constants for work with local DB

        public const string ClientLocalDbName = "Clients";

        public static string DefaultTestClientName(int number) => $"AutoTestClient{number}";

        public static string DefaultTestClientEmail(int number) => $"autoTestClient{number}@autoTest.com";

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

        public const string BrandName = "ATtestBrand_01";
        public const string ChannelName = "ATtestChannel";
        public const string GroupName = "ATtestGroup";
        public const string AgentName = "ATtestAgent";

        public const string AdminDefaultName = "SuperAdmin";
        public const string BrandAdminDefaultName = "BrandAdmin";

        public const string UserRole = "roleName";

        public const string GoogleCredentials = "googleCredentials";

        #endregion

        #region Cookies

        public const string AccessToken = "accessToken";

        #endregion
    }
}