using AT_Menora.Core.Api.Models;
using Newtonsoft.Json;
using Newtonsoft.Json.Linq;
using RestSharp;

namespace AT_Menora.Core.Api.Methods
{
    public class ApiMethods
    {
        /// <summary>
        /// This method returns token value in parsed Json from response 
        /// </summary>
        /// <param name="controllerUrl"> Base url </param>
        /// <param name="methodUrl"> Route </param>
        /// <param name="reqMethod"> HTTP method </param>
        /// <param name="obj"> Json from response </param>
        /// <returns> Token in string  </returns>
        public JToken GetAccessToken(string controllerUrl, string methodUrl, Method reqMethod, object parameters, string keyName = "accessToken")
        {
            var response = new BaseRequest(controllerUrl: controllerUrl, methodUrl: methodUrl, reqMethod: reqMethod)
                .SendRestRequestWithoutAnalyze(dataInBody: parameters, dataInParams: null);
            var token = JToken.Parse(response.Content)[keyName];

            return token;
        }

        public string GetWebStorageAccessToken(object user, string keyName = "accessToken")
        {
            var response = new BaseRequest(controllerUrl: BackEndRequestsMethods.BaseUrl, methodUrl: BackEndRequestsMethods.AuthPath, reqMethod: Method.Post)
                .SendRestRequestWithoutAnalyze(dataInBody: user, dataInParams: null);
            var token = (string)JToken.Parse(response.Content)[keyName];

            return JsonConvert.SerializeObject(new AccessToken(token), Formatting.None);
        }
    }
}
