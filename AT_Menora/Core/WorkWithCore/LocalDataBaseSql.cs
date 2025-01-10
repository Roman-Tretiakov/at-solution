using AT_Menora.HelperProject;
using Dapper;
using System.Data;
using static AT_Menora.Core.Constants.Constants;
using SqlConnection = Microsoft.Data.SqlClient.SqlConnection;

namespace AT_Menora.Core.WorkWithCore
{
    public enum LocalDbType
    {
        OriginalDb,
        CopiesDb
    }

    public enum ResultType
    {
        All,
        First,
        Single
    }

    public class LocalDataBaseSql
    {
        public readonly string ConnectionString;

        public LocalDataBaseSql(string catalogName, LocalDbType dbType)
        {
            ConnectionString = dbType switch
            {
                LocalDbType.OriginalDb =>
                    $@"Data Source=(LocalDB)\MSSQLLocalDB;AttachDbFilename={ConnectionStringToSourceLocalDb(catalogName)};Initial Catalog={catalogName};Integrated Security=True",
                LocalDbType.CopiesDb =>
                    $@"Data Source=(LocalDB)\MSSQLLocalDB;AttachDbFilename={ConnectionStringToCopiesLocalDb(catalogName)};Initial Catalog={catalogName};Integrated Security=True",
                _ => throw new NotImplementedException()
            };
        }

        public List<T> GetAll<T>()
        {
            using (IDbConnection db = new SqlConnection(ConnectionString))
            {
                return db.Query<T>($"SELECT * FROM {typeof(T).Name}s").ToList();
            }
        }

        public dynamic Get<T>(string sqlQuery, ResultType resultType)
        {
            using (IDbConnection db = new SqlConnection(ConnectionString))
            {
                return resultType switch
                {
                    ResultType.All => db.Query<T>(sqlQuery).ToList(),
                    ResultType.First => db.QueryFirstOrDefault<T>(sqlQuery),
                    ResultType.Single => db.QuerySingleOrDefault<T>(sqlQuery)
                };
            }
        }

        public dynamic GetByParams<T>(IDictionary<string, object> queryParams, ResultType resultType)
        {
            var sqlExp = queryParams
                .Aggregate(string.Empty, (current, dict) => current + $"{dict.Key} = {dict.Value} AND ")
                .Trim().TrimEnd('A', 'N', 'D');
            var sqlQuery = $"SELECT * FROM {typeof(T).Name}s WHERE {sqlExp}";

            using (IDbConnection db = new SqlConnection(ConnectionString))
            {
                return resultType switch
                {
                    ResultType.All => db.Query<T>(sqlQuery).ToList(),
                    ResultType.First => db.QueryFirstOrDefault<T>(sqlQuery),
                    ResultType.Single => db.QuerySingleOrDefault<T>(sqlQuery)
                };
            }
        }

        public dynamic GetAsync<T>(string fieldName, object value, ResultType resultType = ResultType.All)
        {
            var sqlQuery = $"SELECT * FROM {typeof(T).Name}s WHERE {fieldName} = {value}";

            using (IDbConnection db = new SqlConnection(ConnectionString))
            {
                return resultType switch
                {
                    ResultType.All => db.QueryAsync<T>(sqlQuery, new { value }),
                    ResultType.First => db.QueryFirstOrDefaultAsync<T>(sqlQuery, new { value }),
                    ResultType.Single => db.QuerySingleOrDefaultAsync<T>(sqlQuery, new { value })
                };
            }
        }

        public void Create<T>(T entity)
        {
            var properties = entity.GetPropertiesAsDictionary();
            var fields = string.Join(", ", properties.Keys);
            var values = string.Concat("@", string.Join(", @", properties.Keys));
            var sqlQuery = $"INSERT INTO {typeof(T).Name}s ({fields}) VALUES({values})";

            using (IDbConnection db = new SqlConnection(ConnectionString))
            {
                db.Execute(sqlQuery, entity);
            }
        }

        public int CreateMany<T>(List<T> entities)
        {
            var name = typeof(T).Name;
            var properties = entities[0].GetPropertiesAsDictionary();
            var fields = string.Join(", ", properties.Keys);
            var values = string.Concat("@", string.Join(", @", properties.Keys));
            var sqlQuery = $"INSERT INTO {name}s ({fields}) VALUES({values})";

            using (IDbConnection db = new SqlConnection(ConnectionString))
            {
                return db.Execute(sqlQuery, entities);
            }
        }

        public int Update<T>(T entity, string sqlQuery)
        {
            using (IDbConnection db = new SqlConnection(ConnectionString))
            {
                return db.Execute(sqlQuery, entity);
            }
        }

        public T Delete<T>(string fieldName, object value)
        {
            var sqlQuery = $"DELETE FROM {typeof(T).Name}s WHERE {fieldName} = {value}";

            using (IDbConnection db = new SqlConnection(ConnectionString))
            {
                return db.Query<T>(sqlQuery, new { value }).FirstOrDefault();
            }
        }

        public IEnumerable<int> Query(string sqlQuery)
        {
            using (IDbConnection db = new SqlConnection(ConnectionString))
            {
                return db.Query<int>(sqlQuery);
            }
        }
    }
}
