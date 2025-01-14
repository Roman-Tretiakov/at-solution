namespace AT_Menora.Core.Constants
{
    public static class Context
    {
        public const string WebDriver = "webDriver";
        public const string SuperAdminAccessToken = "superAdminAccessToken";
        public static string BrandAdminAccessToken = "brandAdminAccessToken";

        #region WorkWithEntities

        public const string CurrentAdmin = "currentSuperAdmin";
        public const string CurrentAgent = "currentAgent";

        #endregion

        #region WorkWithScenarioDictionary

        public const string ScenarioAgents = "scenarioAgents";
        public const string ScenarioAdmins = "scenarioAdmins";

        #endregion

        #region Miscellaneous

        public const string List = "itemList";
        public const string NewDialogCounterValue = "newDialogCounterValue";
        public const string ActiveDialogCounterValue = "activeDialogCounterValue";
        public const string AssignedDialogCounterValue = "assignedDialogCounterValue";
        public const string ClientMessagesTimes = "clientMessageTimes";
        public const string AgentMessagesTimes = "agentMessageTimes";
        public const string DialogMessages = "dialogMessages";
        public const string CurrentSystemLanguage = "currentSystemLanguage";

        #endregion

        #region WorkWithApiRequests

        public const string CurrentResponse = "currentResponse";

        #endregion
    }
}