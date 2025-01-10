using Newtonsoft.Json;

namespace AT_Menora.Core.Api.Models
{
    public class SearchClientsFilter
    {
        [JsonProperty("count")]
        public int Count { get; set; }

        [JsonProperty("offset")]
        public int Offset { get; set; }

        [JsonProperty("searchBy")]
        public string[] SearchBy { get; set; }

        [JsonProperty("searchValue")]
        public string[] SearchValue { get; set; }

        [JsonProperty("sorting")]
        public SortParameters Sorting { get; set; }
    }

    public class SortParameters
    {
        [JsonProperty("parameter")]
        public string Parameter { get; set; }

        [JsonProperty("sortOrder")]
        public string SortOrder { get; set; }
    }
}
