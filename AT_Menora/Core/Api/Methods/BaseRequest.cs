using AT_Menora.HelperProject.Context;
using Newtonsoft.Json;
using RestSharp;
using System.Net;
using System.Text.RegularExpressions;
using System.Web;
using Azure;
using static AT_Menora.HelperProject.SupportMethods;
using AT_Menora.HelperProject;

namespace AT_Menora.Core.Api.Methods
{
    public class BaseRequest
    {
        private RestClient _client;
        private readonly RestRequest _request;
        private readonly RestClientOptions _options;

        public BaseRequest(string controllerUrl, string methodUrl, Method reqMethod, CookieContainer cookies = null)
        {
            _options = new RestClientOptions(controllerUrl + methodUrl) { CookieContainer = cookies, Timeout = TimeSpan.FromSeconds(120) };
            _client = new RestClient(_options);
            _request = new RestRequest { Method = reqMethod };
        }

        /// <summary>
        /// Sends rest request with content-type - application/x-www-form-urlencoded.
        /// </summary>
        /// <param name="parameters"></param>
        /// <returns></returns>
        public RestResponse SendRestRequestUrlencoded(object parameters = null) =>
            SendRestRequest(parameters, new Dictionary<string, string>
            {
                { "content-type", "application/x-www-form-urlencoded" }
            });

        /// <summary>
        /// Sends request to download data.
        /// </summary>
        /// <param name="pathToTempFile"></param>
        /// <param name="parameters"></param>
        /// <param name="headers">If header is null than adds "content-type", "application/json" header by default.</param>
        /// <returns></returns>
        public string SendDownloadRequest(string pathToTempFile, object parameters = null, Dictionary<string, string> headers = null)
        {
            headers ??= new Dictionary<string, string> { { "content-type", "application/json" } };

            if (_request.Method != Method.Get)
            {
                _request.AddJsonBody(parameters);
                _request.RequestFormat = DataFormat.Json;
            }
            else if (parameters != null)
            {
                foreach (var param in parameters.GetPropertiesAsDictionary())
                    if (param.Value != null)
                        _request.AddParameter(param.Key, param.Value.ToString());
                headers = new Dictionary<string, string>();
            }

            SaveAs(_client.DownloadData(_request), pathToTempFile);
            SendRestRequest(headers: headers);

            return pathToTempFile;
        }

        /// <summary>
        /// Sends data in XML format.
        /// </summary>
        /// <param name="data"></param>
        /// <returns></returns>
        public RestResponse SendXmlData(string data)
        {
            _request.AddParameter("application/xml", data, ParameterType.RequestBody);
            return SendRestRequest(null, new Dictionary<string, string>());
        }

        public RestResponse SendRestRequestMultipart(string filePath)
        {
            _request.AlwaysMultipartFormData = true;

            _request.AddHeader("Content-Type", "multipart/form-data;");

            _request.AddFile("file", filePath);

            var response = _client.Execute(_request);
            response.AnalyzeResponse();

            return response;
        }

        /// <summary>
        /// Sends Rest request.
        /// </summary>
        /// <param name="parameters"></param>
        /// <param name="headers">If header is null than adds "content-type", "application/json" header by default.</param>
        /// <param name="filePath"></param>
        /// <param name="fileContentType"></param>
        /// After sending the request, the status code is analyzed, if the status code is not listed then exception is thrown.
        /// Listed status codes: HttpStatusCode.OK, HttpStatusCode.Created, HttpStatusCode.Accepted, HttpStatusCode.PartialContent,
        /// HttpStatusCode.NonAuthoritativeInformation, HttpStatusCode.NoContent, HttpStatusCode.ResetContent
        /// <returns></returns>
        public RestResponse SendRestRequest(object parameters = null, Dictionary<string, string> headers = null,
            string filePath = null, string fileContentType = "application/octet-stream")
        {
            headers ??= new Dictionary<string, string> { { "content-type", "application/json" } };

            //Add Headers
            foreach (var i in headers)
                switch (i.Key.ToLower())
                {
                    case "user-agent":
                        _options.UserAgent = i.Value;
                        _client = new RestClient(_options);
                        break;
                    case "authorization":
                        _request.AddHeader(i.Key, $"Bearer {i.Value}");
                        break;
                    default:
                        _request.AddHeader(i.Key, i.Value);
                        break;
                }

            //Add parameters to body.
            if (parameters != null)
            {
                if ((headers.Values.Any(h => h.Contains("application/json"))
                     || headers.Values.Any(h => h.Contains("application/vnd.api+json"))) && _request.Method != Method.Get)
                {
                    if (parameters.GetType().Name.Equals("String") && ((string)parameters).IsValidJson())
                        _request.AddJsonBody(parameters);
                    else
                    {
                        var json = JsonConvert.SerializeObject(parameters, Formatting.None);
                        _request.AddParameter("application/json", json, ParameterType.RequestBody);
                    }
                }
                else
                    foreach (var param in parameters.GetPropertiesAsDictionary())
                        if (param.Value != null)
                            _request.AddParameter(param.Key, param.Value.ToString());
            }

            if (filePath != null && File.Exists(filePath))
                _request.AddParameter(fileContentType, File.ReadAllBytes(filePath), ParameterType.RequestBody);
            else if (filePath != null)
                _request.AddParameter(fileContentType, filePath, ParameterType.RequestBody);

            var response = _client.Execute(_request);

            SaveResponseToContext(_options.BaseUrl.AbsoluteUri, response);
            response.AnalyzeResponse();

            return response;
        }

        public RestResponse SendRestRequest(object dataInBody, object dataInParams, Dictionary<string, string> headers = null,
            string filePath = null, string fileContentType = "application/octet-stream")
        {
            headers ??= new Dictionary<string, string> { { "content-type", "application/json" } };

            //Add Headers
            foreach (var i in headers)
                switch (i.Key.ToLower())
                {
                    case "user-agent":
                        _options.UserAgent = i.Value;
                        _client = new RestClient(_options);
                        break;
                    case "authorization":
                        _request.AddHeader(i.Key, $"Bearer {i.Value}");
                        break;
                    default:
                        _request.AddHeader(i.Key, i.Value);
                        break;
                }

            //Add parameters to body.
            if (dataInBody != null)
            {
                if ((headers.Values.Any(h => h.Contains("application/json"))
                     || headers.Values.Any(h => h.Contains("application/vnd.api+json"))) && _request.Method != Method.Get)
                {
                    if (dataInBody.GetType().Name.Equals("String") && ((string)dataInBody).IsValidJson())
                        _request.AddJsonBody(dataInBody);
                    else
                    {
                        var json = JsonConvert.SerializeObject(dataInBody, Formatting.None);
                        _request.AddParameter("application/json", json, ParameterType.RequestBody);
                    }
                }
                else
                    foreach (var param in dataInBody.GetPropertiesAsDictionary())
                        if (param.Value != null)
                            _request.AddParameter(param.Key, param.Value.ToString());
            }

            //Add parameters to query params
            if (dataInParams != null)
                foreach (var elem in GetParamsDictionary(dataInParams))
                {
                    _request.AddQueryParameter(elem.Key, elem.Value);
                }

            if (filePath != null && File.Exists(filePath))
                _request.AddParameter(fileContentType, File.ReadAllBytes(filePath), ParameterType.RequestBody);
            else if (filePath != null)
                _request.AddParameter(fileContentType, filePath, ParameterType.RequestBody);

            var response = _client.Execute(_request);

            SaveResponseToContext(_options.BaseUrl.AbsoluteUri, response);
            response.AnalyzeResponse();

            return response;
        }

        public void SendRestApiRequest(object dataInBody, object dataInParams, Dictionary<string, string> headers = null)
        {
            headers ??= new Dictionary<string, string> { { "content-type", "application/json" } };

            //Add Headers
            foreach (var i in headers)
                switch (i.Key.ToLower())
                {
                    case "user-agent":
                        _options.UserAgent = i.Value;
                        _client = new RestClient(_options);
                        break;
                    case "authorization":
                        _request.AddHeader(i.Key, $"Bearer {i.Value}");
                        break;
                    default:
                        _request.AddHeader(i.Key, i.Value);
                        break;
                }

            //Add parameters to body.
            if (dataInBody != null)
            {
                if ((headers.Values.Any(h => h.Contains("application/json"))
                     || headers.Values.Any(h => h.Contains("application/vnd.api+json"))) && _request.Method != Method.Get)
                {
                    if (dataInBody.GetType().Name.Equals("String") && ((string)dataInBody).IsValidJson())
                        _request.AddJsonBody(dataInBody);
                    else
                    {
                        var json = JsonConvert.SerializeObject(dataInBody, Formatting.None);
                        _request.AddParameter("application/json", json, ParameterType.RequestBody);
                    }
                }
                else
                    foreach (var param in dataInBody.GetPropertiesAsDictionary())
                        if (param.Value != null)
                            _request.AddParameter(param.Key, param.Value.ToString());
            }

            //Add parameters to query params
            if (dataInParams != null)
                foreach (var elem in GetParamsDictionary(dataInParams))
                {
                    _request.AddQueryParameter(elem.Key, elem.Value);
                }

            var response = _client.Execute(_request);

            SaveResponseToContext(_options.BaseUrl.AbsoluteUri, response);
            response.AnalyzeResponse();
        }

        public RestResponse SendRestRequestWithoutAnalyze(object dataInBody, Dictionary<string, object> dataInParams, Dictionary<string, string> headers = null,
            string filePath = null, string fileContentType = "application/octet-stream")
        {
            //Add Headers
            _request.AddHeader("content-type", "application/json");

            if (headers != null)
            {
                foreach (var i in headers)
                    switch (i.Key.ToLower())
                    {
                        case "user-agent":
                            _options.UserAgent = i.Value;
                            _client = new RestClient(_options);
                            break;
                        case "authorization":
                            _request.AddHeader(i.Key, $"Bearer {i.Value}");
                            break;
                        default:
                            _request.AddHeader(i.Key, i.Value);
                            break;
                    }
            }

            //Add items to body.
            if (dataInBody != null)
            {
                if (_request.Method != Method.Get)
                {
                    if (dataInBody.GetType().Name.Equals("String") && ((string)dataInBody).IsValidJson())
                        _request.AddJsonBody(dataInBody);
                    else
                    {
                        var json = JsonConvert.SerializeObject(dataInBody, Formatting.None);
                        _request.AddParameter("application/json", json, ParameterType.RequestBody);
                    }
                }
                else
                    foreach (var param in dataInBody.GetPropertiesAsDictionary())
                        if (param.Value != null)
                            _request.AddParameter(param.Key, param.Value.ToString());
            }

            //Add parameters to query params
            if (dataInParams != null)
                foreach (var elem in dataInParams)
                {
                    _request.AddQueryParameter(elem.Key, elem.Value.ToString());
                }

            if (filePath != null && File.Exists(filePath))
                _request.AddParameter(fileContentType, File.ReadAllBytes(filePath), ParameterType.RequestBody);
            else if (filePath != null)
                _request.AddParameter(fileContentType, filePath, ParameterType.RequestBody);

            var response = _client.Execute(_request);

            if (response.StatusCode != HttpStatusCode.OK)
            {
                while (_request.Attempts <= 5)
                {
                    Thread.Sleep(4000);
                    response = _client.Execute(_request);

                    if (response.StatusCode == HttpStatusCode.OK)
                        return response;
                }

                Logger.Error($"Request at endpoint {_client.Options.BaseUrl} was failed sent '{_request.Attempts} times. '\r\n" +
                            $"Request status: {response.StatusCode}\r\n" +
                            $"Error: {response.ErrorException}");

                throw new RequestFailedException($"Request was failed due to exception: '{response.ErrorException}'");
            }

            return response;
        }

        /// <summary>
        /// Saves response to scenario dictionary.
        /// </summary>
        /// <param name="link"></param>
        /// <param name="response"></param>
        private static void SaveResponseToContext(string link, RestResponse response)
        {
            const string responsesKey = "responses";
            const string currentResponseKey = "currentResponse";
            link = HttpUtility.UrlDecode(link);
            var matches = new Regex(@"https?:\/\/[a-zA-Z0-9:.-]*(?:\/api\/|\/)?([a-zA-Z-0-9\.\/\s]*)?\??.*").Match(link);
            var shortedLink = matches.Groups[1].Value;

            if (ScenarioDictionary.TryGetValue<Dictionary<string, List<RestResponse>>>(responsesKey, out var responses))
            {
                if (!responses.ContainsKey(shortedLink))
                    responses[shortedLink] = new List<RestResponse> { response };
                else
                    responses[shortedLink].Add(response);
            }
            else
                ScenarioDictionary.Add(responsesKey, new Dictionary<string, List<RestResponse>> { { shortedLink, new List<RestResponse> { response } } });

            ScenarioDictionary.Add(currentResponseKey, response);
        }

        /// <summary>
        /// Saves a byte array to a file.
        /// </summary>
        /// <param name="input">Bytes to save.</param>
        /// <param name="path">Full path to save file to.</param>
        public static void SaveAs(byte[] input, string path) =>
            File.WriteAllBytes(path, input);

        public static List<RestResponseCookie> CastCookieCollectionToRestResponseCookieList(CookieCollection cookieCollection) =>
            (from cookie in cookieCollection
             select CastCookieToRestResponseCookie(cookie)).ToList();

        public static RestResponseCookie CastCookieToRestResponseCookie(Cookie cookie)
        {
            return new RestResponseCookie
            {
                Comment = cookie.Comment,
                CommentUri = cookie.CommentUri,
                Domain = cookie.Domain,
                Expires = cookie.Expires,
                Discard = cookie.Discard,
                Expired = cookie.Expired,
                HttpOnly = cookie.HttpOnly,
                Name = cookie.Name,
                Path = cookie.Path,
                Port = cookie.Port,
                Secure = cookie.Secure,
                TimeStamp = cookie.TimeStamp,
                Value = cookie.Value,
                Version = cookie.Version
            };
        }
    }

    public class RestResponseCookie
    {
        public string Comment { get; set; }
        public Uri CommentUri { get; set; }
        public bool Discard { get; set; }
        public string Domain { get; set; }
        public bool Expired { get; set; }
        public DateTime Expires { get; set; }
        public bool HttpOnly { get; set; }
        public string Name { get; set; }
        public string Path { get; set; }
        public string Port { get; set; }
        public bool Secure { get; set; }
        public DateTime TimeStamp { get; set; }
        public string Value { get; set; }
        public int Version { get; set; }
    }
}