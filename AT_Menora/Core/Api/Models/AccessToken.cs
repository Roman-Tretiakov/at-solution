using Newtonsoft.Json;

namespace AT_Menora.Core.Api.Models
{
    public class AccessToken
    {
        [JsonProperty("expires")]
        public string Expires { get; private set; }

        [JsonProperty("accessToken")]
        public string Token { get; private set; }

        public AccessToken(string token, string expires = null)
        {
            Expires = expires;
            Token = token;
        }
    }
}
