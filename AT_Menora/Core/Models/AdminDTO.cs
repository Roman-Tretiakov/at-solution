using System.ComponentModel;
using Newtonsoft.Json;

namespace AT_Menora.Core.Models
{
    public class AdminDTO
    {
        [JsonIgnore]
        public string Token { get; set; }

        [JsonIgnore]
        public bool IsSuperAdminRole { get; set; }

        [JsonProperty("id")]
        public string Id { get; set; }

        [JsonProperty("name")]
        public string Name { get; set; }

        [JsonProperty("phone")]
        public string Phone { get; set; }

        [JsonProperty("email")]
        public string Email { get; set; }

        [JsonProperty("providerID")]
        public string ProviderId { get; set; }

        [JsonProperty("provider")]
        public string Provider { get; set; }

        [JsonProperty("avatar")]
        public string Avatar { get; set; }

        [JsonProperty("status")]
        public string Status { get; set; }

        [JsonProperty("locale")]
        [DefaultValue("en")]
        public string Locale { get; set; }

        [JsonProperty("accessLevel")]
        public string AccessLevel { get; set; }

        [JsonProperty("agentInfo")]
        public string AgentInfo { get; set; }

        [JsonProperty("createdAt")]
        public DateTime? CreatedAt { get; set; }

        [JsonProperty("updatedAt")]
        public DateTime? UpdatedAt { get; set; }

        [JsonProperty("groupIds")]
        public List<string> GroupIds { get; set; }

        [JsonProperty("sessionStatus")]
        public string SessionStatus { get; set; }

        [JsonProperty("emailNotify")]
        public bool EmailNotify { get; set; }

        [JsonProperty("pushNotify")]
        public bool PushNotify { get; set; }

        [JsonProperty("soundNotify")]
        public bool SoundNotify { get; set; }

        [JsonProperty("autoTranslations")]
        public bool AutoTranslations { get; set; }

        [JsonProperty("usedLangs")]
        public List<string> UsedLangs { get; set; }

        public AdminDTO() { }

        public AdminDTO(string admintId, string adminName, string email = null)
        {
            Id = admintId;
            Name = adminName;
            Email = email;
        }

        public override string ToString()
        {
            return $"{Name}";
        }
    }
}
