using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using OpenQA.Selenium;

namespace AT_Menora.POM
{
    internal static class GeneralLocators
    {
        internal static By Spinner = By.CssSelector("circle[class^='MuiCircularProgress-circle']");

        #region ConfirmModalWindow

        internal static By DeleteButton = By.CssSelector("button[aria-label='Delete selected rows']");

        #endregion

    }
}
