using Newtonsoft.Json;
using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace AT_Menora.Core.Models
{
    public class Agent
    {
        [JsonIgnore]
        public string AccessToken { get; set; }

        [JsonProperty("name")]
        public string Name { get; set; }

        [JsonProperty("email")]
        public string Email { get; set; }

        public string Password { get; set; }

        [MaxLength(1)]
        public byte IsUsed { get; set; }
    }
}
