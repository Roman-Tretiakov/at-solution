using System;
using System.Collections.Generic;
using System.Linq;
using System.Net;
using System.Text;
using System.Threading.Tasks;
using AT_Menora.Core.Api.Methods;
using AT_Menora.Core.Constants;
using AT_Menora.Core.WorkWithCore;
using AT_Menora.HelperProject.Context;
using RestSharp;
using static iText.IO.Image.Jpeg2000ImageData;

namespace AT_Menora.Implementations.ApiImplement
{
    internal static class WorkWithApi
    {
        private const string SessionPath = @"/api/auth/session";
        private const string ContactsPath = @"/api/v1/contacts";

        private static readonly string Domain = EnvParams.GetDomainUrlByRole(EntityRole.Admin);
        private static readonly CookieCollection CookieColl = FeatureDictionary.Get<CookieCollection>(Constants.AuthorizeCookies);

        internal static string GetSession(Method method = Method.Get)
        {
            var cookieCont = new CookieContainer();
            cookieCont.Add(CookieColl);

            var response = new BaseRequest(controllerUrl: Domain, methodUrl: SessionPath, reqMethod: method, cookieCont)
                .SendRestRequestWithoutAnalyze(dataInBody: null, dataInParams: null).Content;

            return response;
        }
    }
}
