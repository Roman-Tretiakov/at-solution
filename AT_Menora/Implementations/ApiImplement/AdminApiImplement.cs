using AT_Menora.Core.Constants;
using AT_Menora.Core.Models;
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

    public class AdminApiImplement
    {
        public List<string> AdminRoles { get; private set; }
        public List<AdminDTO> Admins { get; }   

        private readonly AdminDTO Admin = new();
        private readonly string _adminId;
        private readonly string _adminName;
        private readonly string _adminToken;
        private List<KeyValuePair<string, object>> _queryParamsList;

        public AdminApiImplement(string adminName)
        {
            Init(ref Admin, adminName);
            _adminId = Admin.Id;
            _adminName = adminName;
            _adminToken = Admin.Token;
            _queryParamsList = new List<KeyValuePair<string, object>> { new("adminId", _adminId) };
        }
    }
}
