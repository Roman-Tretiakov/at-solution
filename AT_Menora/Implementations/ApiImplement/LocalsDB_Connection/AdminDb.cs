using System.Diagnostics;
using System.Runtime.CompilerServices;
using AT_Menora.Core.Models;
using AT_Menora.HelperProject;
using AT_Menora.Core.WorkWithCore;

namespace AT_Menora.Implementations.ApiImplement.LocalsDB_Connection
{
    public static class AdminDb
    {
        #region AdminSqlRequests

        private const string SqlBaseSelect = $"SELECT * FROM {nameof(Admin)}s";
        private const string SqlBaseUpdate = $"UPDATE {nameof(Admin)}s";

        private static string SqlSelectByRange(string fieldName, int minValue, int maxValue) =>
            $" WHERE {fieldName} BETWEEN {minValue} AND {maxValue}";

        private static string SqlSelectByCondition(string fieldName, string condition, object value) =>
            $" WHERE {fieldName} {condition} {value}";

        private static string SqlUpdate(Admin admin, string fieldName)
        {
            admin.AccessToken = null;
            var sqlField = admin.GetPropertiesAsStringDictionary().Keys
                .Aggregate(string.Empty, (current, field) => current + $"{field} = @{field}, ").TrimEnd().TrimEnd(',');

            return $"{SqlBaseUpdate} SET {sqlField.Trim()} WHERE {fieldName} = @{fieldName}";
        }

        #endregion

        [MethodImpl(MethodImplOptions.Synchronized)]
        public static Admin LockAdmin(LocalDbType dbType)
        {
            LocalDataBaseSql localDb = new("admins", dbType);

            var sqlSelectQuery = SqlBaseSelect
                                 + SqlSelectByCondition("IsUsed", "=", 0);

            Admin admin = null;
            var sw = new Stopwatch();

            sw.Start();

            while (admin == null)
            {
                admin = localDb.Get<Admin>(sqlSelectQuery, ResultType.First);

                if (admin != null)
                {
                    admin.IsUsed = 1;
                    localDb.Update(admin, SqlUpdate(admin, "Email"));

                    Logger.Info($"Admin with name: {admin.Name} is picked up in {dbType} DB");

                    return admin;
                }

                Thread.Sleep(2000);
                
                if (sw.ElapsedMilliseconds >= 120000)
                {
                    sw.Stop();
                    Logger.Error($"Any unoccupied admin is not found in {dbType} DB during {sw.ElapsedMilliseconds} milliseconds");
                    break;
                }
            }

            return null;
        }

        [MethodImpl(MethodImplOptions.Synchronized)]
        public static Admin GetAdmin(LocalDbType dbType, string fieldName, string value)
        {
            LocalDataBaseSql localDb = new("admins", dbType);
            var sqlSelectQuery = SqlBaseSelect
                                 + SqlSelectByCondition(fieldName, "=", $"'{value}'");

            var admin = localDb.Get<Admin>(sqlSelectQuery, ResultType.First);

            if (admin == null)
            {
                Logger.Error($"Admin with field {fieldName} equals {value} is not found in DB");
            }

            return admin;
        }

        [MethodImpl(MethodImplOptions.Synchronized)]
        public static Admin GetRandomAdmin(LocalDbType dbType)
        {
            LocalDataBaseSql localDb = new("admins", dbType);
            var sqlSelectQuery = SqlBaseSelect
                                 + SqlSelectByCondition(nameof(Admin.Name), "!=", "'NULL'");

            var admin = localDb.Get<Admin>(sqlSelectQuery, ResultType.First);

            if (admin == null)
            {
                Logger.Error($"Any admin with field {nameof(Admin.Name)} not equals 'NULL' is not found in DB");
            }

            return admin;
        }

        [MethodImpl(MethodImplOptions.Synchronized)]
        public static void UnlockAdmin(LocalDbType dbType, Admin admin)
        {
            LocalDataBaseSql localDb = new("admins", dbType);

            admin.IsUsed = 0;

            localDb.Update(admin, SqlUpdate(admin, "Email"));

            Logger.Info($"Admin with name: {admin.Name} is unlocked in {dbType} DB");
        }

        [MethodImpl(MethodImplOptions.Synchronized)]
        public static void UnlockAdminByName(LocalDbType dbType, string name)
        {
            LocalDataBaseSql localDb = new("admins", dbType);

            var sqlSelectQuery = SqlBaseSelect
                                 + SqlSelectByCondition("Name", "=", $"'{name}'");

            var admin = localDb.Get<Admin>(sqlSelectQuery, ResultType.First);
            
            admin.IsUsed = 0;

            localDb.Update(admin, SqlUpdate(admin, "Email"));

            Logger.Info($"Admin with name: {admin.Name} is unlocked in {dbType} DB");
        }

        [MethodImpl(MethodImplOptions.Synchronized)]
        public static int? UnlockAllAdmins(LocalDbType dbType)
        {
            LocalDataBaseSql localDb = new("admins", dbType);

            var sqlSelectQuery = SqlBaseSelect
                                 + SqlSelectByCondition("IsUsed", "=", 1);

            var admins = localDb.Get<Admin>(sqlSelectQuery, ResultType.All);

            if (admins != null)
            {
                int adminCount = 0;

                foreach (var admin in admins)
                {
                    admin.IsUsed = 0;
                    adminCount += localDb.Update(admin, SqlUpdate(admin, "Email"));

                    Logger.Info($"Admin with name: {admin.Name} is unlocked in {dbType} DB");
                }

                return adminCount;
            }

            Logger.Info($"Any occupied admin is not found in {dbType} DB");
            return 0;
        }
    }
}
