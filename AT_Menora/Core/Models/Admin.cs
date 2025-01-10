using System.ComponentModel.DataAnnotations;
using System.Net;
using Newtonsoft.Json;

namespace AT_Menora.Core.Models
{
    public class Admin
    {
        [JsonIgnore]
        public Cookie AccessToken { get; set; }

        [JsonProperty("name")]
        public string Name { get; set; }

        [JsonProperty("email")]
        public string Email { get; set; }

        public string Password { get; set; }

        [MaxLength(1)]
        public byte IsUsed { get; set; }
    }
}
