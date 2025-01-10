using System.Diagnostics;
using System.Runtime.CompilerServices;
using AT_Menora.HelperProject;
using AT_Menora.Core.WorkWithCore;
using Agent = AT_Menora.Core.Models.Agent;

namespace AT_Menora.Implementations.ApiImplement.LocalsDB_Connection
{
    public static class AgentDb
    {
        #region AgentSqlRequests

        private const string SqlBaseSelect = $"SELECT * FROM {nameof(Agent)}s";
        private const string SqlBaseUpdate = $"UPDATE {nameof(Agent)}s";

        private static string SqlSelectByRange(string fieldName, int minValue, int maxValue) =>
            $" WHERE {fieldName} BETWEEN {minValue} AND {maxValue}";

        private static string SqlSelectByCondition(string fieldName, string condition, object value) =>
            $" WHERE {fieldName} {condition} {value}";

        private static string SqlUpdate(Agent agent, string fieldName)
        {
            agent.AccessToken = null;
            var sqlField = agent.GetPropertiesAsStringDictionary().Keys
                .Aggregate(string.Empty, (current, field) => current + $"{field} = @{field}, ").TrimEnd().TrimEnd(',');

            return $"{SqlBaseUpdate} SET {sqlField.Trim()} WHERE {fieldName} = @{fieldName}";
        }

        #endregion

        [MethodImpl(MethodImplOptions.Synchronized)]
        public static Agent LockAgent(LocalDbType dbType)
        {
            LocalDataBaseSql localDb = new("Agents", dbType);

            var sqlSelectQuery = SqlBaseSelect
                                 + SqlSelectByCondition("IsUsed", "=", 0);

            Agent agent = null;
            var sw = new Stopwatch();

            sw.Start();

            while (agent == null)
            {
                agent = localDb.Get<Agent>(sqlSelectQuery, ResultType.First);

                if (agent != null)
                {
                    agent.IsUsed = 1;
                    localDb.Update(agent, SqlUpdate(agent, "Email"));

                    Logger.Info($"Agent with name: {agent.Name} is picked up in {dbType} DB");

                    return agent;
                }

                Thread.Sleep(2000);

                if (sw.ElapsedMilliseconds >= 120000)
                {
                    sw.Stop();
                    Logger.Error($"Any unoccupied agent is not found in {dbType} DB during {sw.ElapsedMilliseconds} milliseconds");
                    break;
                }
            }

            return null;
        }

        [MethodImpl(MethodImplOptions.Synchronized)]
        public static Agent GetAgent(LocalDbType dbType, string fieldName, string value)
        {
            LocalDataBaseSql localDb = new("Agents", dbType);
            var sqlSelectQuery = SqlBaseSelect
                                 + SqlSelectByCondition(fieldName, "=", $"'{value}'");

            var agent = localDb.Get<Agent>(sqlSelectQuery, ResultType.First);

            if (agent == null)
            {
                Logger.Error($"Agent with field {fieldName} equals {value} is not found in DB");
            }

            return agent;
        }

        [MethodImpl(MethodImplOptions.Synchronized)]
        public static Agent GetRandomAgent(LocalDbType dbType)
        {
            LocalDataBaseSql localDb = new("Agents", dbType);
            var sqlSelectQuery = SqlBaseSelect
                                 + SqlSelectByCondition(nameof(Agent.Name), "!=", "'NULL'");

            var agent = localDb.Get<Agent>(sqlSelectQuery, ResultType.First);

            if (agent == null)
            {
                Logger.Error($"Any agent with field {nameof(Agent.Name)} not equals 'NULL' is not found in DB");
            }

            return agent;
        }

        [MethodImpl(MethodImplOptions.Synchronized)]
        public static void UnlockAgent(LocalDbType dbType, Agent agent)
        {
            LocalDataBaseSql localDb = new("agents", dbType);

            agent.IsUsed = 0;

            localDb.Update(agent, SqlUpdate(agent, "Email"));

            Logger.Info($"Agent with name: {agent.Name} is unlocked in {dbType} DB");
        }

        [MethodImpl(MethodImplOptions.Synchronized)]
        public static int? UnlockAllAgents(LocalDbType dbType)
        {
            LocalDataBaseSql localDb = new("agents", dbType);

            var sqlSelectQuery = SqlBaseSelect
                                 + SqlSelectByCondition(nameof(Agent.IsUsed), "=", 1);

            var agents = localDb.Get<Agent>(sqlSelectQuery, ResultType.All);

            if (agents != null)
            {
                var agentCount = 0;

                foreach (var agent in agents)
                {
                    agent.IsUsed = 0;
                    agentCount += localDb.Update(agent, SqlUpdate(agent, "Email"));

                    Logger.Info($"Agent with name: {agent.Name} is unlocked in {dbType} DB");
                }

                return agentCount;
            }

            Logger.Info($"Any occupied agent is not found in {dbType} DB");
            return 0;
        }

        [MethodImpl(MethodImplOptions.Synchronized)]
        public static List<Agent> GetAllAgents(LocalDbType dbType)
        {
            LocalDataBaseSql localDb = new("Agents", dbType);
            var sqlSelectQuery = SqlBaseSelect
                                 + SqlSelectByCondition(nameof(Agent.Name), "!=", "'NULL'");

            var list = localDb.Get<Agent>(sqlSelectQuery, ResultType.All);

            return list;
        } 
    }
}
