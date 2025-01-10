using AT_Menora.Core.Constants;
using AT_Menora.Core.Models;
using Newtonsoft.Json;
using Newtonsoft.Json.Linq;
using static AT_Menora.Core.Api.Methods.BackEndRequestsMethods;

namespace AT_Menora.Implementations.ApiImplement
{
    public enum AgentRoleTypes
    {
        Regular, BrandAdmin, SuperAdmin
    }

    public enum BrandActionType
    {
        DeleteRoleBrandAdmin, AddRoleBrandAdmin
    }

    public enum TagsActionType
    {
        DeleteAllTags, DeleteExceptDefault, AddTags, DeleteTags
    }

    public enum AgentActionType
    {
        Added, Add, Deleted, Delete
    }

    public class AgentApiImplement
    {
        public List<string> AgentRoles { get; private set; }
        public List<AgentDTO> Agents { get; }

        public readonly AgentDTO Agent = new();
        private readonly string _agentId;
        private readonly string _agentName;
        private readonly string _agentToken;
        private readonly string _adminToken;
        private List<KeyValuePair<string, object>> _queryParamsList;

        public AgentApiImplement(string agentName)
        {
            Init(ref Agent, agentName);
            _agentId = Agent.Id;
            _agentName = agentName;
            _agentToken = Agent.Token;
            _queryParamsList = new List<KeyValuePair<string, object>> { new("agentId", _agentId) };
        }

        public AgentApiImplement()
        {
            _adminToken = GetTokenByUserName(Constants.AdminDefaultName);
            //Agents = GetAllTestAgents(_adminToken, Constants.AgentName).ToList();
        }




        public List<string> GetAgentTagIds()
        {
            List<string> list = new();
            List<string> agentTags = GetValueByKeyFromEntityData(new AgentDTO(), "name", _agentName, "tags");
            agentTags.ForEach(x => list.Add(JToken.Parse(x).SelectToken("id").ToString()));
            return list;
        }
    }
}
