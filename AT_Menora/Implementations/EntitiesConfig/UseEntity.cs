using AT_Menora.Core.Models;
using AT_Menora.Core.WorkWithCore;
using AT_Menora.HelperProject;
using AT_Menora.Implementations.ApiImplement.LocalsDB_Connection;
using System.Collections;
using static System.Enum;

namespace AT_Menora.Implementations.EntitiesConfig
{
    public static class UseEntity
    {
        private static readonly LocalDbType DbType;

        static UseEntity()
        {
            DbType = Parse<LocalDbType>(TestContext.Parameters.Get("localDBType"));
            //DbType = LocalDbType.CopiesDb;
        }

        public static T GetEntityWithoutLocking<T>(EntityRole role, string fieldName = null, string fieldValue = null)
        {
            object user = role switch
            {
                EntityRole.Admin => fieldName == null || fieldValue == null
                    ? AdminDb.GetRandomAdmin(DbType)
                    : AdminDb.GetAdmin(DbType, fieldName, fieldValue),
                EntityRole.Agent => fieldName == null || fieldValue == null
                    ? AgentDb.GetRandomAgent(DbType)
                    : AgentDb.GetAgent(DbType, fieldName, fieldValue),
                _ => throw new NotImplementedException("This entity type is not valid in current context. "),
            };

            return (T)user;
        }

        public static T LockEntityInDb<T>(EntityRole role)
        {
            object entity = role switch
            {
                EntityRole.Admin => AdminDb.LockAdmin(DbType),
                EntityRole.Agent => AgentDb.LockAgent(DbType),
                _ => throw new NotImplementedException("This entity type is not valid in current context. "),
            };

            if (entity == null)
            {
                Logger.Error($"All entities with role '{role}' are already took from DB. ");
            }

            return (T)entity;
        }

        public static void UnLockEntityInDb(EntityRole role, object entity)
        {
            switch (role)
            {
                case EntityRole.Admin or EntityRole.SuperAdmin: AdminDb.UnlockAdmin(DbType, (Admin)entity); break;
                case EntityRole.Agent: AgentDb.UnlockAgent(DbType, (Agent)entity); break;
                default: throw new NotImplementedException($"{entity.GetType().Name} is unhandled type yet");
            }
        }

        public static void UnLockEntityInDbByName(EntityRole entityRole, string entityName)
        {
            switch (entityRole)
            {
                case EntityRole.Admin:
                    AdminDb.UnlockAdminByName(DbType, entityName);
                    break;

                //TO DO for all entityRole 
            }
        }

        public static void UnLockAllEntitiesInAllDb()
        {
            AdminDb.UnlockAllAdmins(DbType);
            AgentDb.UnlockAllAgents(DbType);
        }

        public static List<T> GetEntitiesListFromDb<T>(EntityRole entityRole)
        {
            IList entitiesList = entityRole switch
            {
                EntityRole.Agent => AgentDb.GetAllAgents(DbType),
                _ => throw new NotImplementedException($"{entityRole} is unhandled type yet")
            };

            return (List<T>)entitiesList;
        }
    }
}
