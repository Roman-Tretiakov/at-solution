using System.Globalization;
using AT_Menora.Core.WorkWithCore;
using OpenQA.Selenium;
using static AT_Menora.HelperProject.SupportMethods;
using Keys = OpenQA.Selenium.Keys;

namespace AT_Menora.HelperProject
{
    public class StringGenerate
    {
        /// <summary>
        /// Get unique or default email.
        /// </summary>
        /// <param name="email"></param>
        /// <returns></returns>
        public string GetEmail(string email = "unique")
        {
            if (email.Equals("default", StringComparison.InvariantCultureIgnoreCase))
            {
                //email = GlobalConstantsAsk.DEFAULT_ADMIN_EMAIL;
            }
            else if (email.Equals("unique", StringComparison.InvariantCultureIgnoreCase))
            {
                //email = GetCurrentDate() + GlobalConst.DEFAULT_MAIL_DOMEN.ToLower();
            }
            return email;
        }

        /// <summary>
        /// Get unique or default password.
        /// </summary>
        /// <param name="password"></param>
        /// <returns></returns>
        public string GetPassword(string password = "unique")
        {
            if (password.Equals("default", StringComparison.InvariantCultureIgnoreCase))
            {
                //password = GlobalConst.DEFAULT_ADMIN_PASSWORD;
            }
            else if (password.Equals("unique", StringComparison.InvariantCultureIgnoreCase))
            {
                //password = "X" + GetCurrentDate() + GetUniqueString(4);
            }
            return password;
        }

        /// <summary>
        /// Get unique or default name 
        /// </summary>
        /// <param name="name"></param>
        /// <returns></returns>
        public string GetFullName(string name = "unique")
        {
            if (name.Equals("unique", StringComparison.InvariantCultureIgnoreCase))
            {
                name = "AutoTest    " + GetUniqueString(4) + GetUniqueString(4);
            }
            else if (name.Equals("default", StringComparison.InvariantCultureIgnoreCase))
            {
                //name = GlobalConst.TEST_AGENT;
            }
            return name;

        }

        /// <summary>
        /// Get unique or default name 
        /// </summary>
        /// <param name="name"></param>
        /// <returns></returns>
        public string GetName(string name = "unique")
        {
            if (name.Equals("unique", StringComparison.InvariantCultureIgnoreCase))
            {
                name = "AutoTest" + GetUniqueString(4) + GetUniqueString(4);
            }
            else if (name.Equals("default", StringComparison.InvariantCultureIgnoreCase))
            {
                //name = GlobalConst.TEST_AGENT;
            }
            return name;

        }

        public string GetChannelName() => "AutoTestChannel" + GetUniqueString(5);

        public string GetAdminName() => "AutoTestAdmin" + GetUniqueString(5);

        /// <summary>
        /// Get unique or default tagname
        /// </summary>
        /// <param name="tagname"></param>
        /// <returns></returns>
        public string GetTagName(string tagname = "unique")
        {
            if (tagname.Equals("unique", StringComparison.InvariantCultureIgnoreCase))
            {
                tagname = "AutoTest" + GetUniqueString(2) + GetUniqueString(2);
            }
            else if (tagname.Equals("default", StringComparison.InvariantCultureIgnoreCase))
            {
                //tagname = GlobalConst.TEST_TAG;
            }
            return tagname;
        }

        /// <summary>
        /// Get unique or default categoryname
        /// </summary>
        /// <param name="brandname"></param>
        /// <returns></returns>
        /// 
        public string GetBrandName(string brandname = "unique")
        {
            if (brandname.Equals("unique", StringComparison.InvariantCultureIgnoreCase))
            {
                brandname = "AutoTest" + GetUniqueString(3) + GetUniqueString(3);
            }
            else if (brandname.Equals("default", StringComparison.InvariantCultureIgnoreCase))
            {
                //brandname = GlobalConst.BRAND_NAME;
            }
            return brandname;
        }

        /// <summary>
        /// Get unique or default categoryname
        /// </summary>
        /// <param name="uniquestring"></param>
        /// <returns></returns>
        /// 
        public string GetUniqueString(int length = 5, string uniquestring = "unique")
        {
            return GetUniqueString(length);
        }

        /// <summary>
        /// Get unique categoryname
        /// </summary>
        /// <returns></returns>
        /// 
        public string GetUniqueSentence()
        {
            return "AutoTest " + GetUniqueString(10) + " " + GetUniqueString(5)
                   + " " + DateTime.Now.ToString(new CultureInfo("en-Us"));
        }

        /// <summary>
        /// Get unique or default categorydiscription
        /// </summary>
        /// <param name="brandurl"></param>
        /// <returns></returns>
        public string GetUrl(string brandUrl = "unique")
        {
            if (brandUrl.Equals("unique", StringComparison.InvariantCultureIgnoreCase))
            {
                // brandUrl = "https://" + GetUniqueString(2) + GetCurrentDate() + GetUniqueString(2) + GlobalConst.DEFAULT_DOMEN.ToLower();
            }
            else if (brandUrl.Equals("default", StringComparison.InvariantCultureIgnoreCase))
            {
                //brandUrl = GlobalConst.BRAND_URL;
            }
            return brandUrl;
        }

        public string GetTitle(string title = "unique")
        {
            return title = "AutoTest" + SupportMethods.GetUniqueString(Lang.En, 2) + GetUniqueString(2);
        }
        public string GetYear(string year = "unique")
        {
            return year = GetUniqueNumberString(4);
        }
        public string GetDiscription(string discription = "unique")
        {
            return discription = "AutoTest" + GetUniqueString(20);
        }
        public string GetProducer(string producer = "unique")
        {
            return producer = "AutoTest" + GetUniqueString(2) + GetUniqueString(2);
        }

        public string GetStringWithEmptyLine(string stringText = null, int stringLenth = 5, int emptyLineCount = 1)
        {
            if (stringText == null) stringText = GetUniqueString(stringLenth);
            for (int i = 1; i <= emptyLineCount; i++) stringText += Keys.Shift + Keys.Enter;
            return stringText;
        }

        public bool IsStringContainsSpecifiedSymbol(string stringValue, string symbol, bool startWithSymbol = false)
        {
            return startWithSymbol
                ? stringValue.StartsWith(symbol)
                : stringValue.Contains(symbol);
        }
    }
}
