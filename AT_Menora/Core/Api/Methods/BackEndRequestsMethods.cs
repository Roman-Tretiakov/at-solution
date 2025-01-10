using AT_Menora.Core.Api.Models;
using AT_Menora.Core.Constants;
using AT_Menora.Core.Models;
using AT_Menora.Core.WorkWithCore;
using AT_Menora.HelperProject;
using AT_Menora.HelperProject.Context;
using AT_Menora.Implementations.EntitiesConfig;
using Newtonsoft.Json;
using Newtonsoft.Json.Linq;
using RestSharp;


namespace AT_Menora.Core.Api.Methods
{
    //This class containes constants and methods need to get/send data from/to Admin BE
    public static class BackEndRequestsMethods
    {
        private enum RequestType
        {
            //enum for getting entity data using id 
            Get = 1,
            //enum for getting list of entities 
            GetList,
            //enum for creating entity
            Create,
            //enum for updating entity data 
            Update,
            //enum for sending request for searching entity
            Search,
            //enum for sending request for delete data
            Delete
        }

        public enum EntityTypes
        {
            Agent, Client, Channel, Group, Brand,
            Tag, UsefulPhrase, PhraseCategory
        }

        public const string AuthPath = "/asp-auth-api/Auth/local";
        public static readonly string BaseUrl = EnvParams.GetDomainUrlByRole(EntityRole.Agent);

        private static string _entityName;

        public const string AdminBePath = "/asp-admin-backend";

        public const string ChannelControllerUrl = "/Channel";
        public const string ChannelListByGroupIdEndpoint = "/channels/byGroupId";
        public const string ChannelByKyeEndpoint = "/Channel/key";

        private const string DefaultSuperAdminName = "AT_SuperAdmin_1";
        private const string RegistrationPath = "/asp-auth-api/Auth/registration";
        public const string AgentControllerUrl = "/Agent";
        private const string AgentMe = "/me";
        public const string AgentAssignTagEndpoint = "/assignTags";
        private const string AgentUnassignTagEndpoint = "/unassignTags";
        private const string AgentSearchEndpoint = "/search";
        private const string AgentBrandnamesEndpoint = "/brandNames";
        private const string AgentRolebrandadminEndpoint = "/brandAdmin";
        private const string AgentRolesuperadminEndpoint = "/superAdmin";
        private const string AgentBanEndpoint = "/agents/ban/byAgentId";
        private const string AgentUnbanEndpoint = "/agents/unban/byAgentId";
        private const string AgentBannedlistEndpoint = "/agents/banned";
        public const string AgentListEndpoint = "/admin/agents";
        public const string GroupControllerUrl = "/Group";
        public const string GroupUpdateForAgentUrl = "/groups/agents";
        public const string GroupTeamleadUrl = "/lead";
        public const string GroupListEndpoint = "/groups/superadmin";
        private const string AddDeleteTagsOfGroup = "/groups/tags";
        private const string BrandControllerUrl = "/Brand";
        private const string BrandListEndpoint = "/brands/superadmin";
        private const string ChannelListEndpoint = "/channels/superadmin";
        public const string ChannelGroupUpdateEndpoint = "/groups";
        public const string ChannelListForSuperAdmin = "/channels/superadmin";
        public const string DialogControllerUrl = "/Dialog";
        private const string DialogListByAgent = "/dialogs/byAgentId";
        public const string DialogListForSuperAdmin = "/dialogs/superadmin";
        public const string DialogListByClientId = "/dialogs/byClientId";
        public const string TagControllerUrl = "/Tag";
        private const string TagAssignEndpoint = "/tag/agents";
        public const string TagListEndpoint = "/admin/tags";
        private const string PhrasesCategoryUrl = "/PhrasesCategory";
        private const string PhrasesCategoryEndpoint = "/category";
        private const string PhrasesCategoriesEndpoint = "/categories";
        private const string RoleControllerUrl = "/Role";
        private const string UsefulphrasesListForAgentEndpoint = "/usefulphrases";
        private const string UsefulphrasesPhraseEndpoint = "/phrase";
        public const string AddDeleteAgentFromGroupUrl = "/groups/agent";
        private const string ClientControllerUrl = "/Client";
        private const string GetClientsByParameters = "/v2/clients";
        private static readonly ApiMethods Request = new();

        /// <summary>
        /// This method uses for object initialization by values getting from Admin BE
        /// </summary>
        /// <typeparam name="T">Type of model class by which object will be creating</typeparam>
        /// <param name="entityName">Name of test entity whom instance will be created</param>
        /// /// <param name="obj">The object whom instance will be created</param>
        /// <returns>Object of T type class</returns>
        public static T Init<T>(ref T obj, string entityName)
        {
            _entityName = entityName;
            var token = GetTokenByUserName(Constants.Constants.AdminDefaultName);
            var keyValues = new Dictionary<string, object> { { "id", GetId(obj, entityName) } };

            obj = GetEntityData(entity: obj, token: token, keyValues: keyValues);

            if (obj is AgentDTO agent) agent.Token = GetTokenByUserName(entityName);
            return obj;
        }

        #region Api requests

        public static void SendApiRequest(Method method, string endpoint, string accessToken, object dataInParams = null, object dataInBody = null)
        {
            var headers = new Dictionary<string, string>
            {
                { "authorization", accessToken },
                { "content-type", "application/json" }
            };

            new BaseRequest(controllerUrl: BaseUrl + AdminBePath, methodUrl: endpoint, reqMethod: method)
                .SendRestApiRequest(dataInBody: dataInBody, dataInParams: dataInParams, headers: headers);
        }

        #endregion

        #region Get Tokens methods

        /// <summary>
        /// This method get token sending request to admin BE
        /// </summary>
        /// <param name="userName">Name of user for whom token will be gotten</param>
        /// <returns>Token for user</returns>
        public static string GetTokenByUserName(string userName)
        {
            object user = null;

            switch (userName)
            {
                case { } when userName.ToLower().Contains("superadmin"):

                    if (FeatureDictionary.TryGetValue(Context.SuperAdminAccessToken, out string adminToken))
                        return adminToken;

                    user = UseEntity.LockEntityInDb<Admin>(EntityRole.Admin);
                    adminToken ??= (string)Request.GetAccessToken(controllerUrl: BaseUrl + AuthPath, methodUrl: "", reqMethod: Method.Post, parameters: user, keyName: "accessToken");

                    FeatureDictionary.Add(Context.SuperAdminAccessToken, adminToken);
                    FeatureDictionary.Add(Context.CurrentSuperAdmin, user);
                    return adminToken;

                case { } when userName.ToLower().Contains("agent"):

                    user = UseEntity.GetEntityWithoutLocking<Agent>(EntityRole.Agent, nameof(Agent.Name), userName);
                    break;
            }

            return (string)Request.GetAccessToken(controllerUrl: BaseUrl + AuthPath, methodUrl: "", reqMethod: Method.Post, parameters: user, keyName: "accessToken");
        }

        public static JToken GetToken(object user)
            => Request.GetAccessToken(controllerUrl: BaseUrl + AuthPath, methodUrl: "", reqMethod: Method.Post, parameters: user, keyName: "accessToken");

        #endregion

        #region Get Methods

        /// <summary>
        /// This method get entity ID sending request to admin BE
        /// </summary>
        /// <param name="obj">Object for whom ID will be gotten</param>
        /// <param name="name">Name of entity for whom ID will be gotten</param>
        /// <param name="requester">Name of requester who requested of entity ID</param>
        /// <returns>Entity ID</returns>
        public static string GetId(object obj, string name, string requester = "admin")
        {
            JToken jObject = null;
            var keyValues = new Dictionary<string, object>();
            var type = obj.GetType().Name.ToLower() == "tags" ? "tag" : obj.GetType().Name.ToLower();

            if (requester.Contains("agent", StringComparison.CurrentCultureIgnoreCase))
                keyValues.Add("agentId", GetId(new AgentDTO(), requester, "admin"));

            var token = GetTokenByUserName(requester.ToLower() == "admin"
                ? Constants.Constants.AdminDefaultName
                : requester);

            var data = GetData(obj, validToken: token, keyValues);

            if (data.Contains("data", StringComparison.CurrentCultureIgnoreCase))
            {
                var jObjects = JToken.Parse(data).SelectToken("data")?.ToList();

                jObject = type is "tagsdto"
                    ? jObjects.Values("tag").First(x => x.SelectToken("name")?.ToString().Trim().Equals(name)
                                                        ?? x.SelectToken(type).SelectToken("name" ?? "text").ToString().Trim().Equals(name))
                    : jObjects.First(x => x.SelectToken("name")?.ToString().Trim().Equals(name)
                                                        ?? x.SelectToken(type).SelectToken("name" ?? "text").ToString().Trim().Equals(name));
            }
            else
            {
                try
                {
                    jObject = JToken.Parse(data).First(x => x.SelectToken("name")?.ToString().Trim().Equals(name) ?? x.SelectToken(type).SelectToken("name").ToString().Trim().Equals(name, StringComparison.CurrentCultureIgnoreCase));
                }
                catch (InvalidOperationException)
                {
                    jObject = JToken.Parse(data).SelectTokens("$..text").First(x => x.ToString().Trim().Equals(name)).Parent?.Parent;
                }
            }

            return jObject?.SelectToken("id")?.ToString() ?? jObject?.SelectToken(type)?.SelectToken("id")?.ToString();
        }

        /// <summary>
        /// This method returns value of specified key in found entity from entity list got by rest request
        /// </summary>
        /// <param name="instance">Instance of entity type from which need to form a list from DB</param>
        /// <param name="fieldKeyName">Name of field by which need to find the entity in the entities list</param>
        /// <param name="fieldValue">Value of field by which need to find the entity in the entities list</param>
        /// <param name="entityFieldKey">Key of entity field by which need to return value</param>
        /// <param name="queryParameters">Parameters to add as query params to request</param>
        /// <param name="requestType">"byFirstMatch" = return when first match is found, "all" = return when all matches are found; by default "byFirstMatch"</param>
        /// <returns>List which contained the value of specified entityFieldKey</returns>
        public static List<string> GetValueByKeyFromEntityData(object instance, string fieldKeyName, string fieldValue, string entityFieldKey, List<KeyValuePair<string, object>> queryParameters = null, DataRequestType requestType = DataRequestType.byFirstMatch)
        {
            _entityName = fieldValue;
            List<JToken> objects = null;
            List<JToken> jObjectList;
            List<string> list = new();
            var keyValues = queryParameters?.ToDictionary(key => key.Key, value => value.Value) ?? new Dictionary<string, object>();
            string type = instance.GetType().Name.ToLower() == "tags" ? "tag" : instance.GetType().Name.ToLower();

            var data = GetData(instance, GetTokenByUserName(Constants.Constants.AdminDefaultName), keyValues);
            jObjectList = JToken.Parse(data).SelectToken("data").ToList();

            if (type == "tag") objects = jObjectList.Values("tag").Where(x => x.SelectToken(fieldKeyName).ToString().Contains(fieldValue)).ToList();
            else objects = jObjectList.Where(x => x.SelectToken(fieldKeyName).ToString().Contains(fieldValue)).ToList();

            foreach (var token in objects)
            {
                var @object = token.SelectTokens(fieldKeyName);
                foreach (var item in @object)
                {
                    if (item.Type is JTokenType.Array ? item.ToString().Trim().Contains(fieldValue) : item.ToString().Trim().Equals(fieldValue))
                    {
                        if (token.SelectToken(entityFieldKey).Type is JTokenType.Array)
                        {
                            foreach (var elem in token.SelectToken(entityFieldKey)) list.Add(elem.ToString());
                        }
                        else list.Add(token.SelectToken(entityFieldKey).ToString());
                        if (requestType == DataRequestType.byFirstMatch) return list;
                    }
                }
            }

            return list;
        }

        /// <summary>
        /// This method send http request to get entity data
        /// </summary>
        /// <param name="obj"></param>
        /// <param name="validToken">Any valid token for getting response with status 200, if NULL then default token</param>
        /// <param name="parameters">params to get data</param>
        /// <returns>Content of gotten response</returns>
        public static string GetData(object obj, string validToken, Dictionary<string, object> parameters)
        {
            EndPointUrlSwitcher(parameters.Count > 0 ? RequestType.Get : RequestType.GetList, obj, out string endPointUrl);

            if (validToken == null || obj is AgentDTO && IsAgentBanned(_entityName))
                validToken = GetTokenByUserName(Constants.Constants.AdminDefaultName);
            try
            {
                return new BaseRequest(controllerUrl: BaseUrl + AdminBePath, methodUrl: endPointUrl, reqMethod: Method.Get) 
                    .SendRestRequestWithoutAnalyze(dataInBody: null, dataInParams: QueryParamsDictionary(parameters),
                        headers: new Dictionary<string, string>() { { "authorization", validToken } }).Content;
            }
            catch (Exception ex)
            {
                Logger.Error($"Request completed with error: {ex.Message}. ");
                throw;
            }
        }

        #endregion    

        #region Support methods      

        public static RestResponse RegistrationOfEntities(object requestBody)
           => new BaseRequest(controllerUrl: BaseUrl, methodUrl: RegistrationPath, reqMethod: Method.Post)
               .SendRestRequestWithoutAnalyze(dataInBody: requestBody, dataInParams: null);

        public static string ParseObjectToJson(object obj)
            => JsonConvert.SerializeObject(obj/*, new JsonSerializerSettings() { NullValueHandling = NullValueHandling.Ignore }*/);

        public static string GetClientsBySearchParameters(string[] searchBy, string[] searchValue)
        {
            var accessToken = GetTokenByUserName(Constants.Constants.AdminDefaultName);
            var searchParameters = new SearchClientsFilter()
            {
                Count = 1000,
                Offset = 0,
                SearchBy = searchBy,
                SearchValue = searchValue,
                Sorting = new SortParameters()
                {
                    Parameter = "entry_date",
                    SortOrder = "desc"
                }
            };

            return new BaseRequest(BaseUrl + AdminBePath, ClientControllerUrl + GetClientsByParameters, Method.Post)
                .SendRestRequestWithoutAnalyze(searchParameters, null, new Dictionary<string, string>()
                {
                    { "authorization", accessToken },
                    { "content-type", "application/json" }
                }).Content!;
        }

        public static AgentDTO GetCurrentAgentDTO(Agent agent)
        {
            var accessToken = GetToken(agent);

            var response = new BaseRequest(BaseUrl + AdminBePath, AgentControllerUrl + AgentMe, Method.Get)
                .SendRestRequestWithoutAnalyze(dataInBody: null, dataInParams: null, headers: new Dictionary<string, string>()
                {
                    { "authorization", (string)accessToken }
                }).Content;

            var agentInstance = JsonConvert.DeserializeObject<AgentDTO>(response);
            agentInstance.UsedLangs ??= new List<string> { "en" };
            agentInstance.Token = (string)accessToken;

            return agentInstance;
        }

        public static dynamic GetEntityData(dynamic entity, string token, Dictionary<string, object> keyValues)
        {
            var type = entity is string ? entity.ToString().ToLower() : entity.GetType().Name.ToLower();
            var data = GetData(entity, token, keyValues);

            return type switch
            {
                "agent" or "agentdto" => JsonConvert.DeserializeObject<AgentDTO>(data),
                _ => throw new Exception("This entity type is not valid"),
            };
        }

        #endregion

        #region Private methods

        private static void EndPointUrlSwitcher(RequestType requestType, object obj, out string url)
        {
            url = null;
            var entity = obj is string objType ? objType.ToLower() : obj.GetType().Name.ToLower();
            switch (requestType)
            {
                case RequestType.Get:
                case RequestType.Update:
                case RequestType.Create:
                case RequestType.Delete:
                    url = entity switch
                    {
                        "generaldataupdatetoagent" => AgentControllerUrl,
                        "agent" or "agentdto" => AgentControllerUrl,
                        "rolebrandadmin" => AgentControllerUrl + AgentRolebrandadminEndpoint,
                        "rolesuperadmin" => AgentControllerUrl + AgentRolesuperadminEndpoint,
                        "adddeleteteamleadtogroup" => GroupControllerUrl + GroupTeamleadUrl,
                        "addtagstogroup" or "deletetagsfromgroup" => GroupControllerUrl + AddDeleteTagsOfGroup,
                        "banagent" => AgentControllerUrl + AgentBanEndpoint,
                        "unbanagent" => AgentControllerUrl + AgentUnbanEndpoint,
                        "brand" => BrandControllerUrl,
                        "brandnameslocales" => AgentControllerUrl + AgentBrandnamesEndpoint,
                        "channeldto" or "generaldataupdatetochannel" => ChannelControllerUrl,
                        "addgrouptochannel" or "deletegroupfromchannel" or "adddeletegroupstochannel" => ChannelControllerUrl + ChannelGroupUpdateEndpoint,
                        "groupdto" or "generaldataupdatetogroup" => GroupControllerUrl,
                        "tagsdto" => TagControllerUrl,
                        "assigntagstoagent" => AgentControllerUrl + AgentAssignTagEndpoint,
                        "unassigntagstoagent" => AgentControllerUrl + AgentUnassignTagEndpoint,
                        "usefulphrases" => PhrasesCategoryUrl + UsefulphrasesListForAgentEndpoint,
                        "phrasescategory" => PhrasesCategoryUrl + PhrasesCategoryEndpoint,
                        "phrasescategories" => PhrasesCategoryUrl + PhrasesCategoriesEndpoint,
                        "adddeletephrasecategory" => PhrasesCategoryUrl + UsefulphrasesPhraseEndpoint,
                        "adddeleteagenttogroup" => GroupControllerUrl + AddDeleteAgentFromGroupUrl,
                        "role" => RoleControllerUrl,
                        "registration" => RegistrationPath,
                        "responseclass" => DialogControllerUrl + DialogListByAgent,
                        _ => throw new Exception($"{entity} entity type is not valid")
                    }; break;
                case RequestType.GetList:
                    url = entity switch
                    {
                        "agentdto" or "agent" => AgentControllerUrl + AgentListEndpoint,
                        "brand" => BrandControllerUrl + BrandListEndpoint,
                        "channeldto" => ChannelControllerUrl + ChannelListEndpoint,
                        "groupdto" => GroupControllerUrl + GroupListEndpoint,
                        "tagsdto" => TagControllerUrl + TagListEndpoint,
                        "phrasescategory" => PhrasesCategoryUrl + UsefulphrasesListForAgentEndpoint,
                        "role" => RoleControllerUrl,
                        "dialogdto" => DialogControllerUrl + DialogListByAgent,
                        _ => throw new Exception($"{entity} entity type is not valid")
                    }; break;
                case RequestType.Search:
                    url = entity switch
                    {
                        "agent" or "agentdto" => AgentControllerUrl + AgentSearchEndpoint,
                        _ => throw new Exception($"{entity} entity type is not valid")
                    }; break;
            }
        }

        private static Dictionary<string, object> QueryParamsDictionary(Dictionary<string, object> paramsPairs)
        {
            Dictionary<string, object> dictionary = new Dictionary<string, object>
            {
               { "Pagination.Count", 50000 },
               { "Pagination.Offset", 0 },
               { "Count", 50000 },
               { "Offset", 0 }
            };
            if (paramsPairs.Count > 0)
                foreach (var keyValue in paramsPairs)
                    dictionary.Add(keyValue.Key, keyValue.Value);

            return dictionary;
        }

        private static bool IsAgentBanned(string agentName)
        {
            List<JToken> agentBannedList;

            var list = new BaseRequest(controllerUrl: BaseUrl + AdminBePath, methodUrl: AgentControllerUrl + AgentBannedlistEndpoint, reqMethod: Method.Get)
                .SendRestRequestWithoutAnalyze(dataInBody: null, dataInParams: null, headers: new Dictionary<string, string>() { { "authorization", GetTokenByUserName(Constants.Constants.AdminDefaultName) } }).Content;

            if (list.Contains("data"))
            {
                agentBannedList = JToken.Parse(list).SelectToken("data").ToList();
            }
            else agentBannedList = JToken.Parse(list).SelectTokens("name").ToList();
            return agentBannedList.Any(x => x.SelectToken("name").Equals(agentName));
        }

        #endregion
    }
}
