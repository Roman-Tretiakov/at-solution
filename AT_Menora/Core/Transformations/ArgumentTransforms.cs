using AT_Menora.Core.Constants;
using AT_Menora.Core.WorkWithCore;
using AT_Menora.Implementations.ApiImplement;
using AT_Menora.HelperProject.Context;
using System.Globalization;
using System.Text.RegularExpressions;
using AT_Menora.Implementations.EntitiesConfig;
using TechTalk.SpecFlow;
using TechTalk.SpecFlow.Bindings;
using TechTalk.SpecFlow.Bindings.Reflection;
using AT_Menora.Core.Models;
using AT_Menora.HelperProject;

namespace AT_Menora.Core.Transformations
{
    /// <summary>
    /// Class with rules for transformation values.
    /// </summary>
    [Binding]
    public class ArgumentTransforms
    {
        private readonly ScenarioContext _scenarioContext;

        public ArgumentTransforms(ScenarioContext scenarioContext)
        {
            _scenarioContext = scenarioContext;
        }

        /// <summary>
        /// Tech function for transformation data form table.
        /// </summary>
        /// <param name="table"></param>
        /// <returns></returns>
        [StepArgumentTransformation]
        public Table TableTransformation(Table table)
        {
            var newTable = new Table((string[])table.Header);

            if (_scenarioContext.ScenarioExecutionStatus == ScenarioExecutionStatus.OK)
                foreach (var row in table.Rows)
                {
                    var valuesOfRow = new List<string>();

                    foreach (var value in row)
                    {
                        var converter = _scenarioContext.ScenarioContainer.Resolve<IStepArgumentTypeConverter>();
                        if (value.Value.Contains(',') && value.Value.Length > 1)
                        {
                            var newValue = string.Empty;

                            foreach (var transformString in TransformToListOfString(value.Value))
                                newValue += $"{converter.Convert(transformString, new RuntimeBindingType(typeof(string)), CultureInfo.CurrentCulture)}, ";

                            valuesOfRow.Add(newValue.TrimEnd().TrimEnd(','));
                        }
                        else
                            valuesOfRow.Add((string)converter.Convert(value.Value, new RuntimeBindingType(typeof(string)), CultureInfo.CurrentCulture));
                    }

                    newTable.AddRow(valuesOfRow.ToArray());
                }

            return newTable;
        }

        /// <summary>
        /// The method for using created unique value with another static string.
        /// Example: created unique guid = "444221" and need to get value "id is 4442211 for user".
        /// Use: "id is 'used unique guid' for user".
        /// Before use this transformation, you need to use "unique" transformation.
        /// </summary>
        /// <param name="part1"></param>
        /// <param name="value">If you save a few unique vales, use "used" with number.
        /// Example: "id is 'used unique guid 2' for user".</param>
        /// <param name="part2"></param>
        /// <returns></returns>
        [StepArgumentTransformation(@"([\s\S]*)'used unique(.*)'([\s\S]*)")]
        public string UsedUniqueTransformWithData(string part1, string value, string part2)
        {
            return $"{part1}{ScenarioDictionary.Get<string>($"unique{value.ToLower()}")}{part2}";
        }

        /// <summary>
        /// The method for using created unique value.
        /// Example: created unique guid = "444221" and need to get it.
        /// Use: "used unique guid".
        /// Before use this transformation, you need to use "unique" transformation.
        /// </summary>
        /// <param name="value">If you save a few unique vales, use "used" with number.
        /// Example: "used unique guid 2".</param>
        /// <returns></returns>
        [StepArgumentTransformation(@"used unique (.*)")]
        public string UsedUniqueTransform(string value)
        {
            return ScenarioDictionary.Get<string>($"unique {value.ToLower()}");
        }

        ///// <summary>
        ///// The method for using created value.
        ///// </summary>
        ///// <param name="value"></param>
        ///// <returns></returns>
        //[StepArgumentTransformation(@"used (?!unique)(.*)")]
        //public string UsedTransform(string value)
        //{
        //    return ScenarioDictionary.Get<string>(value.ToLower());
        //}

        /// <summary>
        /// Generates unique value and save it for re-use.
        /// </summary>
        /// <param name="part1">Start of sentence.</param>
        /// <param name="value">Parameter for choosing a type of generation.
        /// Example "unique email" generate for you some email with AT mask.
        /// Full list of values you can see in "case" blocks.</param>
        /// <param name="number">Number for marking unique value.
        /// Example you need to create 2 users with different unique email.
        /// Use "unique email 1" and "unique email 2".
        /// 0 - min value, 999 - max value.</param>
        /// <param name="part2">End of sentence.</param>
        /// <returns></returns>
        [StepArgumentTransformation(@"([\s\S]*)unique( \D*)(\d{0,3})([\s\S]*)")]
        public string UniqueTransform(string part1, string value, string number, string part2)
        {
            var result = ("unique " + value).Trim();
            value = value.ToLower().Trim();

            if (ScenarioDictionary.DoesKeyExist($"unique {(value + " " + (number.IsEmpty() ? number : (int.Parse(number) - 1).ToString())).Trim()}"))
                Thread.Sleep(10);

            result = value switch
            {
                "string" => SupportMethods.GetUniqueString(Lang.En, 10),
                "email" => (SupportMethods.GetUniqueValue() + "@domain.com").ToLower(),
                "url" => ("https://" + SupportMethods.GetUniqueString(lang: Lang.En, howLongStringIs: 10) + ".com").ToLower(),
                "firstname" or "first name" or "name" => StringTransform.GetFirstName(),
                "lastname" or "last name" => StringTransform.GetLastName(),
                "mail first name" => StringTransform.GetFirstName(),
                "mail last name" => StringTransform.GetLastName(),
                "fullname" or "full name" or "name" => StringTransform.GetFirstName(),
                "useful phrase" or "usefullphrase" => StringTransform.GetUniqueSentence(),
                "text" or "message" => SupportMethods.GetUniqueValue(15),
                "skype" => SupportMethods.GetUniqueString(),
                "int" or "number" => SupportMethods.GetUniqueInt(),
                "password" => SupportMethods.GetUniquePassword(15),
                _ => result
            };

            ScenarioDictionary.Add($"unique {value.ToLower()} {number}".Trim(), result);

            return $"{part1}{result}{part2}";
        }

        /// <summary>
        /// Transforms string to list by ',' as separator.
        /// "a, b, c d e, 12d" => list with 4 elements. 'a', 'b', 'c d e', '12d'.
        /// </summary>
        /// <param name="commaSeparatedList"></param>
        /// <returns></returns>
        [StepArgumentTransformation]
        public List<string> TransformToListOfString(string commaSeparatedList) =>
            commaSeparatedList.Split(new[] { ", " }, StringSplitOptions.None).ToList();

        /// <summary>
        /// Gets default value.
        /// Example: default password.
        /// </summary>
        /// <param name="part1">Start of sentence until 'default'.</param>
        /// <param name="value"> Full list of values you can see in "case" blocks.</param>
        /// <param name="part2">End of sentence after 'password'.</param>
        /// <returns></returns>
        [StepArgumentTransformation(@"([\s\S]*)default (password|admin login|target url)([\s\S]*)")]
        public string DefaultTransform(string part1, string value, string part2) =>
            part1 + value.ToLower() switch
            {
                "password" => Constants.Constants.DefaultPassword,
                _ => "default " + value
            } + part2;

        /// <summary>
        /// Gets current data of lead, manager, promo and others.
        /// </summary>
        /// <param name="type">Full list of parameters you can see in "case" blocks.</param>
        /// <returns></returns>
        [StepArgumentTransformation(@"[Cc]urrent ([Aa]dmin|[Aa]gent|[Cc]lient|[Gg]roup|[Cc]hannel|[Dd]ialog|agent message)")]
        public dynamic CurrentEntityTransform(string type)
        {
            dynamic currentEntity = type.ToLower() switch
            {
                "agent" => ScenarioDictionary.Get<Agent>(Context.CurrentAgent),
                "admin" => ScenarioDictionary.Get<Admin>(Context.CurrentSuperAdmin),
                "agent message" => ScenarioDictionary.Get<string>(Context.LastAgentMessage),
                _ => $"current {type}"
            };

            if (type.ToLower() != "dialog")
                Logger.Info($"Current entity with name: '{currentEntity as string ?? currentEntity.Name}' was got from dictionary.\r\n" +
                            $"for step: '{_scenarioContext.StepContext.StepInfo.Text}' ");

            return currentEntity;
        }

        [StepArgumentTransformation(@"'current ([Aa]dmin|[Aa]gent|[Cc]lient|[Gg]roup|[Cc]hannel) name'")]
        public string CurrentNameTransform(string type)
        {
            var entityName = type.ToLower() switch
            {
                "agent" => ScenarioDictionary.Get<Agent>(Context.CurrentAgent).Name,
                "admin" => ScenarioDictionary.Get<Admin>(Context.CurrentSuperAdmin).Name,
                "group" => ScenarioDictionary.Get<Group>(Context.CurrentGroup).Name,
                _ => $"current {type}"
            };

            Logger.Info($"Current entity name '{entityName}' was got from dictionary.\r\n" +
                        $"for step: '{_scenarioContext.StepContext.StepInfo.Text}' ");
            return entityName;
        }

        [StepArgumentTransformation(@"'([Aa]dmin \d{1,3}|[Aa]gent \d{1,3}|[Cc]lient \d{1,3}|[Gg]roup \d{1,3}|[Cc]hannel \d{1,3})'")]
        public dynamic GetEntitiesTransform(string entityNumber)
        {
            var dictionary = entityNumber.Split(" ", StringSplitOptions.TrimEntries)[0].ToLower() switch
            {
                "admin" => Context.ScenarioAdmins,
                "agent" => Context.ScenarioAgents,
                "client" => Context.ScenarioClients,
                "group" => Context.ScenarioGroups,
                "channel" => Context.ScenarioChannels
            };
            dynamic entity = ScenarioDictionary.Get<Dictionary<string, object>>(dictionary)[entityNumber];

            Logger.Info($"Entity with name: '{entity.Name}' was got in dictionary by name: '{entityNumber}'.\r\n" +
                        $"for step: '{_scenarioContext.StepContext.StepInfo.Text}' ");
            return entity;
        }

        [StepArgumentTransformation(@"'([Aa]dmin \d{1,3}|[Aa]gent \d{1,3}|[Cc]lient \d{1,3}|[Gg]roup \d{1,3}|[Cc]hannel \d{1,3}) (\w.+)'")]
        public string GetEntityPropertyValueTransform(string entityNumber, string fieldName)
        {
            var objectInDictionary = entityNumber.Split(" ", StringSplitOptions.TrimEntries)[0].ToLower() switch
            {
                "admin" => ScenarioDictionary.Get<Dictionary<string, object>>(Context.ScenarioAdmins)[entityNumber],
                "agent" => ScenarioDictionary.Get<Dictionary<string, object>>(Context.ScenarioAgents)[entityNumber],
                "client" => ScenarioDictionary.Get<Dictionary<string, object>>(Context.ScenarioClients)[entityNumber],
                "group" => ScenarioDictionary.Get<Dictionary<string, object>>(Context.ScenarioGroups)[entityNumber],
                "channel" => ScenarioDictionary.Get<Dictionary<string, object>>(Context.ScenarioChannels)[entityNumber]
            };

            object entity = objectInDictionary switch
            {
                Agent agent => new AgentApiImplement(agent.Name),
                _ => throw new NotImplementedException($"This type of object is not implemented yet. ")
            };

            var entityType = entity.GetType();

            foreach (var property in entityType.GetProperties())
            {
                if (property.Name.Equals(fieldName, StringComparison.CurrentCultureIgnoreCase))
                    return property.GetValue(entity)?.ToString();
            }

            throw new ArgumentException($"Field with name '{fieldName}' is absent in the object {entityType}. ");
        }

        [StepArgumentTransformation(@"([Aa]gent [0-9]{1,3}) (id|name)")]
        public string ScenarioAgentIdTransform(string entityNumber, string entityField)
        {
            AgentDTO agentDto;

            if (ScenarioDictionary.TryGetValue(Context.ScenarioAgents, out Dictionary<string, object> dictionary))
            {
                if (dictionary.TryGetValue(entityNumber, out var agent) && agent is Agent castAgent)
                {
                    agentDto = new AgentApiImplement(castAgent.Name).Agent;

                    return entityField switch
                    {
                        "id" => agentDto.Id,
                        "name" => agentDto.Name,
                        _ => throw new ArgumentException("Invalid entity field.", nameof(entityField))
                    };
                }
            }

            var lockedAgent = UseEntity.LockEntityInDb<Agent>(EntityRole.Agent);
            agentDto = new AgentApiImplement(lockedAgent.Name).Agent;

            ScenarioDictionary.Add(Context.CurrentAgent, lockedAgent);
            ScenarioDictionary.AddKeyAndValueToExistDictionary(Context.ScenarioAgents, entityNumber, lockedAgent);

            Logger.Info($"Agent with name: {lockedAgent.Name} is picked in local DB up and saved in dictionary as: '{entityNumber}'\r\n" +
                        $"for step: '{_scenarioContext.StepContext.StepInfo.Text}'. ");

            return entityField switch
            {
                "id" => agentDto.Id,
                "name" => agentDto.Name,
                _ => throw new ArgumentException("Invalid entity field. ", nameof(entityField))
            };
        }

        [StepArgumentTransformation(@"for '(.+)'")]
        [StepArgumentTransformation(@"with '(.+)'")]
        public string ScenarioLockedEntitiesTransform(string value)
        {
            const string pattern = @"(?<entityNumber>(?<role>.+)\s[0-9]{0,3})";
            string name = null, message = null;

            var entityMatches = new Regex(pattern).Matches(value);
            var entityName = entityMatches[0].Groups["entityNumber"].ToString().Trim();
            var userRole = Enum.Parse<EntityRole>(value: entityMatches[0].Groups["role"].ToString().Trim(), ignoreCase: true);

            switch (userRole)
            {
                case EntityRole.Agent:
                    if (ScenarioDictionary.Get<Dictionary<string, object>>(Context.ScenarioAgents).TryGetValue(entityName, out var agent))
                    {
                        var _agent = (Agent)agent;
                        name = _agent.Name;
                        break;
                    }

                    message = $"Agent with name '{entityName}' is not present in '{Context.ScenarioAgents}' scenario dictionary. ";
                    break;

                case EntityRole.Admin:
                    if (ScenarioDictionary.Get<Dictionary<string, object>>(Context.ScenarioAdmins).TryGetValue(entityName, out var admin))
                    {
                        var _admin = (Admin)admin;
                        name = _admin.Name;
                        break;
                    }

                    message = $"Admin with name '{entityName}' is not present in '{Context.ScenarioAdmins}' scenario dictionary. ";
                    break;
            }

            return name ?? throw new Exception(message);
        }

        [StepArgumentTransformation(@"with (.+)")]
        public object ScenarioGetLockedEntitiesTransform(string value)
        {
            object entity = null;
            string message = null;
            var entityMatches = new Regex(@"(?<entityNumber>(?<role>.+)\s[0-9]{0,3})").Matches(value);

            if (entityMatches.Count == 0)
                return value;

            var entityName = entityMatches[0].Groups["entityNumber"].ToString().Trim();
            var userRole = Enum.Parse<EntityRole>(value: entityMatches[0].Groups["role"].ToString().Trim(), ignoreCase: true);

            switch (userRole)
            {
                case EntityRole.Agent:
                    if (ScenarioDictionary.Get<Dictionary<string, object>>(Context.ScenarioAgents).TryGetValue(entityName, out var agent))
                    {
                        entity = (Agent)agent;
                        break;
                    }

                    message = $"Agent with name '{entityName}' is not present in '{Context.ScenarioAgents}' scenario dictionary. ";
                    break;

                case EntityRole.Admin:
                    if (ScenarioDictionary.Get<Dictionary<string, object>>(Context.ScenarioAdmins).TryGetValue(entityName, out var admin))
                    {
                        entity = (Admin)admin;
                        break;
                    }

                    message = $"Admin with name '{entityName}' is not present in '{Context.ScenarioAdmins}' scenario dictionary. ";
                    break;
            }

            return entity ?? throw new Exception(message);
        }

        /// <summary>
        /// Gets name of user locked in DB
        /// </summary>
        /// <param name="value"></param>
        /// <returns></returns>
        [StepArgumentTransformation(@"with name '(.*)'")]
        public string EntityLocksInDbTransform(string value)
        {
            dynamic lockedEntity = null;
            const string pattern = @"(?<userNumber>(?<role>[Bb]randAdmin|[Aa]dmin|[Aa]gent|[Cc]lient|[Gg]roup|[Cc]hannel) [0-9]{0,3})";

            var userMatches = new Regex(pattern).Matches(value);
            var entityName = userMatches[0].Groups["userNumber"].ToString().Trim();
            var isRole = Enum.TryParse<EntityRole>(value: userMatches[0].Groups["role"].ToString().Trim(), ignoreCase: true, out var entityRole);

            switch (entityRole)
            {
                case EntityRole.Admin:
                    lockedEntity = UseEntity.LockEntityInDb<Admin>(entityRole);

                    ScenarioDictionary.Add(Context.CurrentSuperAdmin, lockedEntity);
                    ScenarioDictionary.AddKeyAndValueToExistDictionary(Context.ScenarioAdmins, entityName, lockedEntity);
                    break;

                case EntityRole.Agent:

                    var agents = ScenarioDictionary.Get<Dictionary<string, object>>(Context.ScenarioAgents);

                    if (agents.ContainsKey(entityName))
                    {
                        var agent = (Agent)agents[entityName];
                        lockedEntity = agent;
                        break;
                    }

                    lockedEntity = UseEntity.LockEntityInDb<Agent>(entityRole);

                    ScenarioDictionary.Add(Context.CurrentAgent, lockedEntity);
                    ScenarioDictionary.AddKeyAndValueToExistDictionary(Context.ScenarioAgents, entityName, lockedEntity);
                    break;
            }

            Logger.Info($"\r\nEntity with name: {lockedEntity!.Name} is picked in local DB up and saved in dictionary by '{entityName}' name. ");

            return isRole ? $"{lockedEntity!.Name}" : value;
        }       
    }
}