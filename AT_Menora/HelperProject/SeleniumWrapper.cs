using AT_Menora.Core.WorkWithCore;
using AT_Menora.HelperProject;
using AT_Menora.HelperProject.Context;
using Microsoft.IdentityModel.Tokens;
using OpenQA.Selenium;
using OpenQA.Selenium.Interactions;
using OpenQA.Selenium.Support.Extensions;
using OpenQA.Selenium.Support.UI;
using SeleniumExtras.WaitHelpers;
using System.Collections.ObjectModel;
using System.Diagnostics;
using System.Text;
using System.Text.RegularExpressions;
using Keys = OpenQA.Selenium.Keys;

namespace AT_Menora.HelperProject
{
    public static class SeleniumWrapper
    {
        #region WorkWithElements

        #region Get

        /// <summary>
        /// Gets error for field.
        /// </summary>
        /// <param name="element"></param>
        /// <param name="nesting"></param>
        /// <returns></returns>
        public static string GetErrorForField(IWebElement element, int nesting = 2)
        {
            for (var i = 0; i < nesting; i++)
                element = GetParent(element);
            return element.FindElement(By.CssSelector("span")).Text;
        }

        /// <summary>
        /// Gets error for field on new design.
        /// </summary>
        /// <param name="locator"></param>
        /// <param name="nesting"></param>
        /// <returns></returns>
        public static string GetErrorForFieldNewDesign(By locator, int nesting = 1)
        {
            var element = FindElement(locator);
            for (var i = 0; i < nesting; i++)
                element = GetParent(element);
            return element.FindElement(By.CssSelector("div")).Text;
        }

        /// <summary>
        /// Returns all values from drop-down.
        /// </summary>
        /// <param name="element"></param>
        /// <returns></returns>
        public static List<string> GetValuesFromDropDown(IWebElement element)
        {
            var resValues = new List<string>();

            switch (element.TagName)
            {
                case "select":
                    resValues.AddRange(new SelectElement(element).Options.Select(i => i.Text));
                    break;
                case "button":
                    element.Click();
                    resValues.AddRange(GetParent(element).FindElements(By.CssSelector("ul>li>a")).Select(i => i.Text.IsNullOrEmpty() ? i.GetAttribute("value") : i.Text));
                    element.Click();
                    break;
                case "div":
                    if (element.GetAttribute("class").Contains("container"))
                    {
                        element.Click();
                        resValues.AddRange(FindElements(By.CssSelector("#defaultModal div[class$='option']")).Select(i => i.Text));
                        element.Click();
                    }
                    else
                        foreach (var i in element.FindElements(By.CssSelector("div.item")))
                            resValues.Add(i.Text);
                    break;
                default:
                    throw new WebDriverException($"{element.TagName} does not exist inside an {element}");
            }

            return resValues;
        }

        /// <summary>
        /// Selects element from drop-down.
        /// This method can be used only for drop down which have attribute select otherwise will be an error.
        /// </summary>
        /// <param name="element"></param>
        /// <returns></returns>
        public static string GetSelectedValueFromDropDown(IWebElement element) =>
            new SelectElement(element).SelectedOption.Text;

        /// <summary>
        /// Returns random value from drop-down.
        /// Save value to ScenarioDictionary.Current["random"].
        /// </summary>
        /// <param name="element"></param>
        /// <returns></returns>
        internal static string GetRandomValuesFromDropDown(IWebElement element)
        {
            var randomElementValue = GetValuesFromDropDown(element)[new Random().Next(GetValuesFromDropDown(element).Count)];
            ScenarioDictionary.Current["random"] = randomElementValue;
            return randomElementValue;
        }

        /// <summary>
        /// Gets href attribute from element by locator.
        /// </summary>
        /// <param name="locator"></param>
        /// <returns></returns>
        public static string GetHrefFromElement(By locator) =>
            FindElement(locator).GetAttribute("href");

        /// <summary>
        /// Gets href attribute from Web element.
        /// </summary>
        /// <param name="element"></param>
        /// <returns></returns>
        public static string GetHrefFromElement(IWebElement element) =>
            element.GetAttribute("href");

        /// <summary>
        /// Finds parent of element by class name.
        /// </summary>
        /// <param name="element"></param>
        /// <param name="className"></param>
        /// <returns></returns>
        public static IWebElement GetElementParentByClass(IWebElement element, string className)
        {
            try
            {
                var parent = element;
                do
                    parent = parent.FindElement(By.XPath("./parent::*"));
                while (!parent.GetAttribute("class").Equals(className));

                return parent;
            }
            catch
            {
                return null;
            }
        }

        /// <summary>
        /// Gets Parent of element.
        /// </summary>
        /// <param name="element"></param>
        /// <returns></returns>
        public static IWebElement GetParent(IWebElement element) =>
            element.FindElement(By.XPath("./parent::*"));

        /// <summary>
        /// Gets Parent of element.
        /// </summary>
        /// <param name="element"></param>
        /// <param name="number"></param>
        /// <returns></returns>
        public static IWebElement GetParent(IWebElement element, int number)
        {
            var selector = ".";

            for (var i = 0; i < number; i++)
                selector += "/parent::*";

            return element.FindElement(By.XPath(selector));
        }

        public static string GetCssSelector(this IWebElement element)
        {
            var cssSelector = new StringBuilder(element.TagName);

            var id = element.GetAttribute("id");
            if (!string.IsNullOrEmpty(id))
            {
                cssSelector.Append($"#{id}");
                return cssSelector.ToString();
            }

            var className = element.GetAttribute("class");
            if (!string.IsNullOrEmpty(className))
            {
                cssSelector.AppendFormat(".{0}", className.Replace(" ", "."));
            }

            return cssSelector.ToString();
        }

        #endregion

        #region Set

        /// <summary>
        /// Sets text from the clipboard to the field using keys combination.
        /// </summary>
        /// <param name="field"></param>
        public static void SetTextFromTheClipboard(IWebElement field)
        {
            var action = new Actions(GetDriver());

            action.Click(field)
                .KeyDown(Keys.Control)
                .SendKeys(field, "V")
                .KeyUp(Keys.Control)
                .Perform();
        }

        /// <summary>
        /// Clears and sends value to any field.
        /// </summary>
        /// <param name="element"></param>
        /// <param name="value"></param>
        public static void ClearAndSendValue(IWebElement element, string value)
        {
            element.SendKeys(Keys.Control + "a" + Keys.Delete);
            element.SendKeys(value);
        }

        /// <summary>
        /// Clears field and enters new value.
        /// </summary>
        /// <param name="locator"></param>
        /// <param name="text"></param>
        public static void ClearAndSendValue(By locator, string text)
        {
            var element = GetDriver().FindElement(locator);
            element.Clear();
            element.SendKeys(text);
        }

        /// <summary>
        /// Selects element from drop-down.
        /// </summary>
        /// <param name="element"></param>
        /// <param name="elementName"></param>
        public static void SelectValueFromDropDown(IWebElement element, string elementName)
        {
            var isElementSelected = false;

            if (elementName.Equals("random", StringComparison.InvariantCultureIgnoreCase))
                elementName = GetRandomValuesFromDropDown(element);
            switch (element.TagName.ToLower())
            {
                case "select":
                    var selectElement = new SelectElement(element);
                    for (var i = 0; i < selectElement.Options.Count; i++)
                        if (selectElement.Options[i].Text.Contains(elementName))
                        {
                            selectElement.SelectByIndex(i);
                            isElementSelected = true;
                            break;
                        }
                    break;
                case "button":
                    element.Click();
                    if (element.Text == elementName)
                    {
                        element.Click();
                        isElementSelected = true;
                    }
                    else foreach (var i in GetParent(element).FindElements(By.CssSelector("ul>li>a")))
                            if (i.Text.Contains(elementName) || i.GetAttribute("innerText").ToLower().Equals(elementName.ToLower()))
                            {
                                i.Click();
                                isElementSelected = true;
                                break;
                            }
                    break;
                case "div":
                case "label":
                    element.Click();
                    if (element.GetAttribute("class").Contains("container"))
                    {
                        FindElement(By.XPath($"//div[contains(@class,'option')]//span[text()='{elementName}']/../.."))
                            .Click();
                        isElementSelected = true;
                    }
                    else if (IsElementVisible(By.Id("root")))
                    {
                        if (element.Text != elementName)
                        {
                            if (TryFindElement(By.XPath($"//div[contains(@class,'option')]//span[text()='{elementName}']/../.. | //li[contains(@role,'option')]//span[text()='{elementName}']/.."), out var option))
                            {
                                MoveToElement(option);
                                option.Click();
                            }
                            else
                            {
                                ScrollByPixels(0, 100, By.XPath("//*[contains(@class,'option') or contains(@role,'option')]/.."));
                                FindElement(By.XPath($"//div[contains(@class,'option')]//span[text()='{elementName}']/../.. | //li[contains(@role,'option')]//span[text()='{elementName}']/..")).Click();
                            }
                        }
                        else
                            element.Click();

                        isElementSelected = true;
                    }
                    else
                    {
                        var dropDownList = TryFindElements(By.CssSelector("div.item"), out var dropDown)
                            ? dropDown
                            : FindElements(By.CssSelector(".xc-select_list .xc-select__item")).ToList();

                        foreach (var i in dropDownList.Where(i =>
                            i.Text.Contains(elementName) || i.GetAttribute("innerText").Contains(elementName)))
                        {
                            i.Click();
                            isElementSelected = true;
                            break;
                        }
                    }
                    break;
                case "input":
                    element.SendKeys(elementName);
                    element.SendKeys(Keys.Enter);
                    isElementSelected = true;
                    break;
                default:
                    throw new WebDriverException($"{element.TagName} does not exist inside an {element}");
            }

            if (!isElementSelected)
                throw new Exception($"Element with name '{elementName}' does not selected.");
        }

        /// <summary>
        /// Clears input text.
        /// </summary>
        /// <param name="element">The IWebElement of the input text.</param>
        public static void ClearInputText(IWebElement element)
        {
            element.SendKeys(Keys.End);

            while (element.GetAttribute("value").Length > 0)
            {
                element.SendKeys(Keys.Backspace);
                Thread.Sleep(10);
            }
        }

        #endregion

        #region Check

        /// <summary>
        /// Checks does element contain element with locator.
        /// </summary>
        /// <param name="element"></param>
        /// <param name="locator"></param>
        /// <returns></returns>
        public static bool DoesElementContainElement(IWebElement element, By locator)
        {
            try
            {
                element.FindElement(locator);
                return true;
            }
            catch
            {
                return false;
            }
        }

        /// <summary>
        /// Checks if element is displayed.
        /// </summary>
        /// <param name="locator">The locator of the element</param>
        /// <param name="waitTime">Maximum waiting time</param>
        /// <param name="waitPageLoad"></param>
        public static bool IsElementVisible(By locator, int waitTime = 3, bool waitPageLoad = true)
        {
            try
            {
                WaitElementVisible(locator, waitTime, waitPageLoad);
                return true;
            }
            catch (WebDriverException)
            {
                return false;
            }
        }

        public static bool IsTextInElementVisible(string text, By locator)
            => FindElements(locator).Any(x => x.Text.Trim().ToLower() == text.Trim().ToLower());

        /// <summary>
        /// Checks is element is disabled by locator.
        /// </summary>
        /// <param name="locator"></param>
        /// <returns></returns>
        public static bool IsElementDisabled(By locator) =>
            IsElementDisabled(FindElement(locator));

        /// <summary>
        /// Checks if element is disabled.
        /// </summary>
        /// <param name="element"></param>
        /// <returns></returns>
        public static bool IsElementDisabled(IWebElement element) =>
            bool.Parse(element.GetAttribute("disabled") ?? "false");

        /// <summary>
        /// Checks by class is element disabled.
        /// </summary>
        /// <param name="locator"></param>
        /// <returns></returns>
        public static bool IsElementDisabledByClass(By locator) =>
            FindElement(locator).GetAttribute("class").Equals("disabled");

        /// <summary>
        /// Checks is element with locator is ReadOnly.
        /// </summary>
        /// <param name="locator"></param>
        /// <returns></returns>
        public static bool IsElementReadOnly(By locator) =>
            IsElementReadOnly(FindElement(locator));

        /// <summary>
        /// Checks is element is ReadOnly.
        /// </summary>
        /// <param name="element"></param>
        /// <returns></returns>
        public static bool IsElementReadOnly(IWebElement element) =>
            bool.Parse(element.GetAttribute("readOnly") ?? "false");

        /// <summary>
        /// Checks if an element is clickable.
        /// </summary>
        /// <param name="locator">The locator of the element.</param>
        /// <param name="waitTime">Maximum waiting time.</param>
        public static bool IsElementClickable(By locator, int waitTime = 3)
        {
            bool res;
            try
            {
                WaitElementClickable(locator, waitTime);
                res = true;
            }
            catch (WebDriverException)
            {
                res = false;
            }

            return res;
        }

        /// <summary>
        /// Checks if an element is clickable.
        /// </summary>
        /// <param name="element">The locator of the element.</param>
        /// <param name="waitTime">Maximum waiting time.</param>
        public static bool IsElementClickable(IWebElement element, int waitTime = 3)
        {
            bool res;
            try
            {
                WaitElementClickable(element, waitTime);
                res = true;
            }
            catch (WebDriverException)
            {
                res = false;
            }

            return res;
        }

        /// <summary>
        /// Checks is the array sorted alphabetically (from A to Z).
        /// </summary>
        /// <param name="array"></param>
        /// <returns></returns>
        public static bool IsAlphabetOrderComparing(string[] array)
        {
            var isSorted = true;
            for (var i = 0; i < array.Length - 1; i++)
                if (string.Compare(array[i], array[i + 1], StringComparison.OrdinalIgnoreCase) > 0)
                {
                    isSorted = false;
                    break;
                }
            return isSorted;
        }

        /// <summary>
        /// Checks is the array sorted ascending.
        /// </summary>
        /// <param name="array"></param>
        /// <returns></returns>
        public static bool IsAscendingOrderComparing(string[] array)
        {
            var isSorted = true;
            for (var i = 0; i < array.Length - 1; i++)
                if (int.Parse(array[i]) > int.Parse(array[i + 1]))
                {
                    isSorted = false;
                    break;
                }
            return isSorted;
        }

        /// <summary>
        /// Checks is the array sorted non alphabetically (from Z to A).
        /// </summary>
        /// <param name="array"></param>
        /// <returns></returns>
        public static bool IsNonAlphabetOrderComparing(string[] array)
        {
            var isSorted = true;
            for (var i = 0; i < array.Length - 1; i++)
                if (string.Compare(array[i], array[i + 1], StringComparison.OrdinalIgnoreCase) < 0)
                {
                    isSorted = false;
                    break;
                }
            return isSorted;
        }

        /// <summary>
        /// Checks is the array sorted descending.
        /// </summary>
        /// <param name="array"></param>
        /// <returns></returns>
        public static bool IsDescendingOrderComparing(string[] array)
        {
            var isSorted = true;
            for (var i = 0; i < array.Length - 1; i++)
                if (int.Parse(array[i]) < int.Parse(array[i + 1]))
                {
                    isSorted = false;
                    break;
                }
            return isSorted;
        }

        /// <summary>
        /// Checks is the list sorted alphabetically (from A to Z).
        /// </summary>
        /// <param name="list"></param>
        /// <returns></returns>
        public static bool IsAlphabetOrderComparing(List<string> list) =>
            IsAlphabetOrderComparing(list.ToArray());

        /// <summary>
        /// Checks is the list sorted alphabetically (from A to Z).
        /// </summary>
        /// <param name="list"></param>
        /// <returns></returns>
        public static bool IsAscendingOrderComparing(List<string> list) =>
            IsAscendingOrderComparing(list.ToArray());

        /// <summary>
        /// Checks is the list sorted non alphabetically (form Z to A).
        /// </summary>
        /// <param name="list"></param>
        /// <returns></returns>
        public static bool IsNonAlphabetOrderComparing(List<string> list) =>
            IsNonAlphabetOrderComparing(list.ToArray());

        /// <summary>
        /// Checks is the list sorted non alphabetically (form Z to A).
        /// </summary>
        /// <param name="list"></param>
        /// <returns></returns>
        public static bool IsDescendingOrderComparing(List<string> list) =>
            IsDescendingOrderComparing(list.ToArray());

        /// <summary>
        /// Checks if the text can be truncated for this item.
        /// </summary>
        /// <param name="element"></param>
        /// <returns></returns>
        public static bool IsTextTruncated(IWebElement element) =>
            element.GetAttribute("class").Contains("text-truncate");

        /// <summary>
        /// Checks is element by locator is link.
        /// </summary>
        /// <param name="locator"></param>
        /// <returns></returns>
        public static bool ElementIsLink(By locator) =>
            FindElement(locator).GetAttribute("href") != null;

        /// <summary>
        /// Finds text on opened page.
        /// </summary>
        /// <param name="text"></param>
        /// <returns>Returns true if text successfully found</returns>
        public static bool IsTextVisibleOnPage(string text) =>
            IsElementVisible(By.XPath($"//*[contains(text(), '{text}')]"));

        public static bool IsElementDisplayed(By locator, int waitTime = 20, bool waitPageLoad = true, string elementText = null)
        {
            if (elementText != null)
                return IsTextVisibleOnPage(elementText);

            return IsElementVisible(locator, waitTime, waitPageLoad);
        }

        public static bool IsElementWithAttributeDisplayed(By locator, string attributeName, string attributeValue, bool waitPageLoad = true, int waitTime = 8)
            => FindElement(locator, waitTime, waitPageLoad).GetAttribute(attributeName).Contains(attributeValue);

        public static bool IsPageByItemSelected(ItemType itemType, By locator, object itemName = null, string itemValue = null)
        {
            var _driver = GetDriver();
            var tabCount = _driver.WindowHandles.Count;
            for (int i = 0; i < tabCount; i++)
            {
                _driver.SwitchTo().Window(_driver.WindowHandles[i]);
                switch (itemType)
                {
                    case ItemType.WebElement:
                        if (IsElementDisplayed(locator, 8, true, itemValue)) return true; break;
                    case ItemType.ValueOfAttribute:
                        if (IsElementWithAttributeDisplayed(locator, (string)itemName, itemValue)) return true; break;
                    case ItemType.Text:
                        if (IsTextVisibleOnPage(itemValue)) return true; break;
                }
            }
            return false;
        }

        #endregion

        #region Actions

        /// <summary>
        /// Safety click on web element.
        /// If exception was raised then exception will be logging and program continue to work
        /// </summary>
        /// <param name="element"></param>
        /// <param name="customMessage">Custom message to be added if exception is raised</param>
        public static void TryClick(this IWebElement element, string customMessage = null)
        {
            try
            {
                element.Click();
            }
            catch (Exception e)
            {
                Logger.Error($"Clicking on element raised exception: '{e.InnerException}'" +
                             $"{customMessage}. ");
            }
        }

        /// <summary>
        /// Clicks on element by mouse.
        /// </summary>
        /// <param name="element"></param>
        public static void ClickOnElementByMouse(IWebElement element) =>
            new Actions(GetDriver()).Click(element).Perform();

        public static void ClickElementByRightButtonMouse(string element)
        {
            var action = new Actions(GetDriver());
            action.ContextClick(FindElementByText(element)).Perform();
        }

        /// <summary>
        /// Hovers mouse over the element.
        /// </summary>
        /// <param name="elem">pass the element</param>
        /// <param name="offsetX"></param>
        /// <param name="offsetY"></param>
        public static void HoverMouseOnElement(IWebElement elem, int offsetX = 50, int offsetY = 30)
        {
            var actions = new Actions(GetDriver());
            actions.MoveToElement(elem, offsetX, offsetY).Build().Perform();
        }

        /// <summary>
        /// First clamps the left mouse button and then moves to a specific point in the found element.
        /// </summary>
        /// <param name="element">The element on which the action will be carried out.</param>
        /// <param name="x">Starting point from where it will begin.</param>
        /// <param name="y">Starting point from where it will begin.</param>
        /// <param name="a">The end point where it will be finished.</param>
        /// <param name="b">The end point where it will be finished.</param>
        public static void MovePressedLeftMouseBtn(IWebElement element, int x, int y, int a, int b) =>
            new Actions(GetDriver()).MoveToElement(element, x, y).ClickAndHold()
                .MoveToElement(element, a, b).Release().Build().Perform();

        /// <summary>
        /// Scrolls to the up of page.
        /// </summary>
        public static void ScrollUp() =>
            GetDriver().ExecuteJavaScript("window.scrollTo(0, 0)");

        /// <summary>
        /// Scrolls to the down of page.
        /// </summary>
        public static void ScrollDown() =>
            GetDriver().ExecuteJavaScript("window.scrollTo(0, document.body.scrollHeight)");

        /// <summary>
        /// Scrolls to the down of element by locator.
        /// </summary>
        public static void ScrollDown(By locator)
        {
            var data = new Regex("By.*: (.*)").Match(locator.ToString()).Groups[1];
            GetDriver().ExecuteJavaScript($"document.querySelector(\"{data}\").scrollIntoView({{block: 'end'}});");
        }

        /// <summary>
        /// Этот метод выбирает по имени элемент из списка элементов в указанном дроп-дауне, кликая по элементу
        /// </summary>
        /// <param name="dropDownElement"> вэб-элемент дроп-дауна </param>
        /// <param name="itemName"> имя элемента в дроп-дауне. По дефолту выбирается рандомно, если имя не указано </param>
        /// <param name="childElementType"> тип вложенного элемента (например: >div, >div>div, >li и т.п.), указывается с префиксом вложенного элемента ">". По умолчанию = ">div" </param>
        /// <returns> имя, выбранного элемента </returns>
        public static string SelectItemInDropDown(IWebElement dropDownElement, string itemName = "random", string childElementType = ">div")
        {
            var list = dropDownElement.FindElements(By.CssSelector($".{dropDownElement.GetAttribute("class")}{childElementType}")).Where(x => x.Text.Length > 0).ToList();
            int index;

            if (itemName.ToLower() == "random")
                index = new Random().Next(0, list.Count - 1);
            else
                index = list.FindIndex(x => x.Text.ToLower().Trim().Equals(itemName.ToLower().Trim()));

            list[index].Click();
            return list[index].Text;
        }

        /// <summary>
        /// Takes horizontal scrolling to the element by locator.
        /// </summary>
        public static void HorizontalScrollToElement(By toElement, string scrollingElement = "document")
        {
            var toLocator = new Regex("By.*: (.*)").Match(toElement.ToString()).Groups[1];
            GetDriver().ExecuteJavaScript($"document.querySelector('{scrollingElement}').scrollTo(document.querySelector('{toLocator}').offsetLeft,0)");
        }

        /// <summary>
        /// Takes horizontal scrolling to the element.
        /// </summary>
        public static void OffsetHorizontalScroll(IWebElement element, string scrollingElement = "document") =>
            GetDriver().ExecuteJavaScript($"document.querySelector('{scrollingElement}').scrollTo({element.Location.X},0)");

        /// <summary>
        /// Scrolls in element by pixels.
        /// </summary>
        /// <param name="locator">Only cssSelector.</param>
        /// <param name="offSetX"></param>
        /// <param name="offSetY"></param>
        public static void ScrollByPixels(By locator, int offSetX, int offSetY)
        {
            var toLocator = new Regex("By.*: (.*)").Match(locator.ToString()).Groups[1];
            GetDriver().ExecuteJavaScript($"document.querySelector(\"{toLocator}\").scrollTo({offSetX},{offSetY})");
        }

        /// <summary>
        /// Scrolls in element by pixels.
        /// </summary>
        /// <param name="locator">Only xpath.</param>
        /// <param name="offSetX"></param>
        /// <param name="offSetY"></param>
        public static void ScrollByPixels(int offSetX, int offSetY, By locator)
        {
            var toLocator = new Regex("By.*: (.*)").Match(locator.ToString()).Groups[1];
            GetDriver().ExecuteJavaScript($"document.evaluate(\"{toLocator}\", document, null, XPathResult.FIRST_ORDERED_NODE_TYPE, null).singleNodeValue.scrollTo({offSetX},{offSetY})");
        }

        /// <summary>
        /// Moves to element if element is visible on DOM.
        /// </summary>
        public static void MoveToElement(IWebElement element)
        {
            var actions = new Actions(GetDriver());
            actions.MoveToElement(element);
            actions.Perform();
        }

        /// <summary>
        /// Scrolls to web element on page.
        /// </summary>
        /// <param name="element"></param>
        public static void ScrollElementIntoView(IWebElement element) =>
            GetDriver().ExecuteJavaScript("window.scroll(" + element.Location.X + "," + (element.Location.Y - 200) + ");");

        #endregion

        #endregion

        #region WorkWithBrowser

        #region IFrame

        /// <summary>
        /// Switches to parent Frame.
        /// </summary>
        public static void SwitchToParentFrame() =>
            GetDriver().SwitchTo().ParentFrame();

        /// <summary>
        /// Switches to Frame by Web element.
        /// </summary>
        /// <param name="element"></param>
        public static void SwitchToFrame(IWebElement element)
        {
            WaitForSpinner();
            GetDriver().SwitchTo().Frame(element);
        }

        /// <summary>
        /// Switches to Frame by locator.
        /// </summary>
        /// <param name="locator"></param>
        public static void SwitchToFrame(By locator) =>
            GetDriver().SwitchTo().Frame(GetDriver().FindElement(locator));

        #endregion

        #region Page

        /// <summary>
        /// Selects browser tab.
        /// </summary>
        /// <param name="tabNum">One based tab number</param>
        public static void SelectBrowserTab(int tabNum) =>
            GetDriver().SwitchTo().Window(GetDriver().WindowHandles[tabNum - 1]);

        /// <summary>
        /// Gets index of current browser tab.
        /// </summary>
        /// <returns></returns>
        public static int GetIndexCurrentTab()
        {
            var currentTab = GetDriver().CurrentWindowHandle;
            var allTab = GetDriver().WindowHandles;
            var res = 1;

            for (var i = 0; i < allTab.Count; i++)
            {
                if (!allTab[i].Equals(currentTab)) continue;
                res = i;
                break;
            }

            return ++res;
        }

        /// <summary>
        /// Opens new browser tab.
        /// </summary>
        public static void OpenNewTab()
        {
            ((IJavaScriptExecutor)GetDriver()).ExecuteScript("window.open();");
            SwitchToLastBrowserTab();
        }

        public static void OpenNewTabWithoutSwitching()
            => ((IJavaScriptExecutor)GetDriver()).ExecuteScript("window.open();");

        /// <summary>
        /// Gets known whether the specified page is open.
        /// </summary>
        /// <param name="pageName">As in url.</param>
        /// <returns></returns>
        public static bool IsOpenPage(string pageName) =>
            GetDriver().Url.Contains(pageName);

        public static bool IsPageOpened(string pageName)
        {
            if (WindowHandles.IsNullOrEmpty())
                return false;

            int tabCount = GetCountOfBrowserTab();

            for (var i = 1; i <= tabCount; i++)
            {
                SelectBrowserTab(i);
                if (IsOpenPage(pageName))
                    return true;
            }

            return false;
        }

        /// <summary>
        /// Duplicates current page.
        /// </summary>
        public static void DuplicateCurrentPage()
        {
            var currentLink = GetCurrentUrl();
            OpenNewTab();
            GoToUrl(currentLink);
        }

        /// <summary>
        /// Closes current page.
        /// </summary>
        /// <returns></returns>
        public static void CloseCurrentPage()
        {
            for (var tabs = GetDriver().WindowHandles; tabs.Count > 1; tabs = GetDriver().WindowHandles)
            {
                GetDriver().SwitchTo().Window(tabs[^1]);
                GetDriver().Close();
            }
            GetDriver().SwitchTo().Window(GetDriver().WindowHandles[0]);
        }

        public static ReadOnlyCollection<string> WindowHandles
            => GetDriver().WindowHandles;

        public static ITargetLocator SwitchTo()
            => GetDriver().SwitchTo();

        #endregion

        #region Driver

        /// <summary>
        /// Adds cookie to WebDriver.
        /// </summary>
        /// <param name="cookie"></param>
        public static void AddCookie(System.Net.Cookie cookie) =>
            GetDriver().Manage().Cookies.AddCookie(new Cookie(cookie.Name, cookie.Value, cookie.Domain, cookie.Path, null));

        /// <summary>
        /// Deletes all cookie of WebDriver.
        /// </summary>
        public static void DeleteAllCookies() =>
            GetDriver().Manage().Cookies.DeleteAllCookies();

        /// <summary>
        /// Deletes cookie by name from opened browser.
        /// </summary>
        /// <param name="name"></param>
        public static void DeleteCookie(string name) =>
            GetDriver().Manage().Cookies.DeleteCookieNamed(name);

        /// <summary>
        /// Gets known current page url.
        /// </summary>
        /// <returns></returns>
        public static string GetCurrentUrl() =>
            GetDriver().Url;

        /// <summary>
        /// Switches browser to previous tab.
        /// </summary>
        public static void GoToPreviousTab()
        {
            var tabs = GetDriver().WindowHandles;

            GetDriver().SwitchTo().Window(tabs[tabs.ToList().FindIndex(window => window.Equals(GetDriver().CurrentWindowHandle)) - 1]);
        }

        /// <summary>
        /// Refreshes page.
        /// </summary>
        public static void RefreshPage(bool waitAjax = true)
        {
            GetDriver().Navigate().Refresh();

            WaitForSpinner();
            WaitPageIsLoaded();
            if (waitAjax)
                WaitAjaxIsNotComplete();
            WaitLoaderIsDisabled();
        }

        /// <summary>
        /// Switches browser to last tab.
        /// </summary>
        public static void SwitchToLastBrowserTab() =>
            GetDriver().SwitchTo().Window(GetDriver().WindowHandles.Last());

        /// <summary>
        /// Gets number of open tabs from opened browser.
        /// </summary>
        /// <returns></returns>
        public static int GetCountOfBrowserTab() =>
            GetDriver().WindowHandles.Count;

        /// <summary>
        /// Opens URL.
        /// </summary>
        /// <param name="url"></param>
        public static void GoToUrl(string url)
        {
            GetDriver().Navigate().GoToUrl(url);
            WaitPageIsLoaded();
        }


        public static void GoToUrlWithDataInStorage(string baseUrl, string pageUrl, StorageType type, string key, object value)
        {
            GoToUrl(baseUrl);

            SetDataToWebStorage(type, key, value);
            Thread.Sleep(3000);

            GoToUrl(baseUrl + pageUrl);
        }

        /// <summary>
        /// Gets current WebDriver from FeatureDictionary.Current["webDriver"].
        /// If WebDriver is absent in FeatureDictionary.Current["webDriver"] - create new WebDriver.
        /// </summary>
        /// <returns></returns>
        public static IWebDriver GetDriver()
        {
            if (!FeatureDictionary.Current.ContainsKey("webDriver"))
                FeatureDictionary.Current["webDriver"] = WebDriverHelper.CreateWebDriver();
            return FeatureDictionary.Get<IWebDriver>("webDriver");
        }

        #endregion

        #endregion

        #region Find

        /// <summary>
        /// Finds element om given wait time if doesn't find throws new exception.
        /// </summary>
        /// <param name="locator"></param>
        /// <param name="waitTime"></param>
        /// <param name="waitPageLoad"></param>
        /// <returns></returns>
        public static IWebElement FindElement(By locator, int waitTime = 10, bool waitPageLoad = true)
        {
            WaitElementVisible(locator, waitTime, waitPageLoad);
            return GetDriver().FindElement(locator);
        }

        /// <summary>
        /// Finds element by text on opened page.
        /// </summary>
        /// <param name="text"></param>
        /// <returns></returns>
        public static IWebElement FindElementByText(string text)
        {
            return FindElement(By.XPath($"//*[contains(text(), '{text}')]"));
        }

        /// <summary>
        /// Finds element by text on opened page.
        /// </summary>
        /// <param name="elements"></param>
        /// <param name="text"></param>
        /// <returns></returns>
        public static IWebElement FindElementByText(ReadOnlyCollection<IWebElement> elements, string text)
        {
            return elements.First(i => i.Text.ToLower().Contains(text.ToLower()));
        }

        public static IWebElement FindElementByPartialText(string text, ReadOnlyCollection<IWebElement> elements)
            => elements.First(x => x.Text.ToLower().Contains(text.ToLower()));

        /// <summary>
        /// Finds several elements by locator in given time.
        /// </summary>
        /// <param name="locator"></param>
        /// <param name="waitTime"></param>
        /// <param name="waitPageLoad"></param>
        /// <returns></returns>
        public static ReadOnlyCollection<IWebElement> FindElements(By locator, int waitTime = 30, bool waitPageLoad = true)
        {
            WaitElementVisible(locator, waitTime, waitPageLoad);
            return GetDriver().FindElements(locator);
        }

        /// <summary>
        /// Tries to find several elements by locator in Web element and save them to list.
        /// </summary>
        /// <param name="element"></param>
        /// <param name="locator"></param>
        /// <param name="webElements"></param>
        /// <returns></returns>

        public static IWebElement SearchMessageByTextOrAndLocator(string text, By locator = null)
        {
            if (text != null && locator == null)
            {
                return FindElementByText(text);
            }
            if (locator != null && text != null)
            {
                return FindElements(locator).First(x => x.Text.ToLower().Trim() == text.ToLower().Trim());
            }
            throw new Exception("This text is not found");
        }

        public static bool TryFindElementsInElement(IWebElement element, By locator, out List<IWebElement> webElements)
        {
            try
            {
                webElements = element.FindElements(locator).ToList();
                if (webElements.Count == 0)
                    throw new Exception("Result of found elements failure.");

                return true;
            }
            catch
            {
                webElements = null;
                return false;
            }
        }

        /// <summary>
        /// Tries to find element by locator and saves it to webElement.
        /// </summary>
        /// <param name="element"></param>
        /// <param name="locator"></param>
        /// <param name="webElement"></param>
        /// <returns></returns>
        public static bool TryFindElementInElement(IWebElement element, By locator, out IWebElement webElement)
        {
            try
            {
                webElement = element.FindElement(locator);
                return true;
            }
            catch
            {
                webElement = null;
                return false;
            }
        }

        public static (bool, IWebElement) TryGetElementInElement(IWebElement element, By locator, out IWebElement webElement)
        {
            try
            {
                webElement = element.FindElement(locator);
                return (true, webElement);
            }
            catch
            {
                webElement = null;
                return (false, null);
            }
        }

        /// <summary>
        /// Tries to find several elements by locator and saves them to list.
        /// </summary>
        /// <param name="locator"></param>
        /// <param name="webElements">parameter which stores found elements.</param>
        /// <param name="waitTime"></param>
        /// <param name="waitPageLoad"></param>
        /// <returns>Return true if elements successfully found.</returns>
        public static bool TryFindElements(By locator, out List<IWebElement> webElements, int waitTime = 25, bool waitPageLoad = true)
        {
            try
            {
                webElements = FindElements(locator, waitTime, waitPageLoad).ToList();
                return true;
            }
            catch
            {
                webElements = null;
                return false;
            }
        }

        /// <summary>
        /// Tries to find element by locator and saves it to webElement.
        /// </summary>
        /// <param name="locator"></param>
        /// <param name="webElement">parameter which stores found elements.</param>
        /// <param name="waitTime"></param>
        /// <param name="waitPageLoad"></param>
        /// <returns>true if elements successfully found.</returns>
        public static bool TryFindElement(By locator, out IWebElement webElement, int waitTime = 25, bool waitPageLoad = true)
        {
            try
            {
                webElement = FindElement(locator, waitTime, waitPageLoad);
                return true;
            }
            catch
            {
                webElement = null;
                return false;
            }
        }

        /// <summary>
        /// Tries to find element by locator in another element.
        /// </summary>
        /// <param name="element"></param>
        /// <param name="locator"></param>
        /// <returns></returns>
        public static bool TryFindElement(this IWebElement element, By locator)
        {
            try
            {
                element.FindElement(locator);
                return true;
            }
            catch
            {
                return false;
            }
        }

        /// <summary>
        /// Finds element in another element by locator in given time.
        /// </summary>
        /// <param name="element"></param>
        /// <param name="locator"></param>
        /// <param name="waitTime"></param>
        /// <returns></returns>
        public static IWebElement Find(this IWebElement element, By locator, int waitTime = 4)
        {
            var stopWatch = Stopwatch.StartNew();

            do
                try
                {
                    return element.FindElement(locator);
                }
                catch (Exception e)
                {
                    Logger.Warning(e.Message);
                    Thread.Sleep(100);
                }
            while (stopWatch.Elapsed.Seconds <= waitTime);

            throw new WebDriverException($"Element with locator '{locator}' has not been found in another element in {waitTime} seconds.");
        }

        public static bool TryFind(this IWebElement element, By locator, out IWebElement find, int waitTime = 5)
        {
            var stopWatch = Stopwatch.StartNew();

            do
                try
                {
                    find = element.FindElement(locator);
                    return true;
                }
                catch (Exception e)
                {
                    Logger.Warning(e.Message);
                    Thread.Sleep(100);
                }
            while (stopWatch.Elapsed.Seconds <= waitTime);

            find = null;
            return false;
        }

        public static IWebElement FindOrNullElement(this IWebElement element, By locator, int waitTime = 4)
        {
            try
            {
                return element.FindElement(locator);
            }
            catch (Exception e)
            {
                Logger.Warning(e.Message);
            }

            return null;
        }

        #endregion

        #region Wait

        public static By WaitСlickability(By locator, int waitTime = 60)
            => IsElementClickable(locator, waitTime)
                ? locator
                : throw new ElementClickInterceptedException($"Element is not clickable in {waitTime} sec");

        public static IWebElement WaitElementIsClickable(IWebElement locatorOrWebElement, int waitTime = 20)
            => new WebDriverWait(GetDriver(), TimeSpan.FromSeconds(waitTime)).Until(ExpectedConditions.ElementToBeClickable(locatorOrWebElement));

        public static By WaitVisibilityOfAllElements(By locator, int waitTime = 60)
        {
            new WebDriverWait(GetDriver(), TimeSpan.FromSeconds(waitTime)).Until(ExpectedConditions.VisibilityOfAllElementsLocatedBy(locator));
            return locator;
        }

        /// <summary>
        /// Waits until page updating.
        /// </summary>
        public static void WaitForPageUpdated()
        {
            WaitPageIsLoaded();
            WaitRequestsIsNotComplete();
            WaitLoaderIsDisabled();
        }

        /// <summary>
        /// Waits until page loading in given time.
        /// </summary>
        /// <param name="waitTime"></param>
        public static void WaitPageIsLoaded(int waitTime = 20)
        {
            var executor = (IJavaScriptExecutor)GetDriver();

            for (var i = 0; i < waitTime * 4; i++)
            {
                if (((string)executor.ExecuteScript("return document.readyState")).Equals("complete"))
                    return;
                Thread.Sleep(250);
            }

            throw new Exception($"Page has not been loaded in {waitTime} seconds");
        }

        /// <summary>
        /// Waits until request completing and page loading.
        /// </summary>
        /// <param name="waitTime"></param>
        public static void WaitWhilePageIsChanging(int waitTime = 30)
        {
            WaitRequestsIsNotComplete(waitTime);
            WaitPageIsLoaded(waitTime);
        }

        /// <summary>
        /// Waits until Ajax is not complete.
        /// </summary>
        /// <param name="waitTime">Default is 60 sec/1 min.</param>
        public static void WaitAjaxIsNotComplete(int waitTime = 60)
        {
            for (var i = 0; i < waitTime * 4; i++)
            {
                if ((long)((IJavaScriptExecutor)GetDriver()).ExecuteScript("return jQuery.active") == 0)
                    return;
                Thread.Sleep(250);
            }
        }

        /// <summary>
        /// Waits until request completing.
        /// </summary>
        /// <param name="waitTime"></param> 
        public static void WaitRequestsIsNotComplete(int waitTime = 60)
        {
            var scriptToExecute = "var performance = window.performance || window.mozPerformance || window.msPerformance || window.webkitPerformance || {}; var network = performance.getEntries() || {}; return network.length;";
            var netData = (long)((IJavaScriptExecutor)GetDriver()).ExecuteScript(scriptToExecute);

            for (var i = 0; i < waitTime; i++)
            {
                Thread.Sleep(500);
                var waitNetData = (long)((IJavaScriptExecutor)GetDriver()).ExecuteScript(scriptToExecute);
                if (waitNetData.Equals(netData))
                    i = waitTime;
                else
                    netData = waitNetData;
            }
        }

        /// <summary>
        /// Waits until loader is disabled.
        /// </summary>
        /// <param name="waitTime"></param>
        /// <exception cref="Exception"></exception>
        public static void WaitLoaderIsDisabled(int waitTime = 30)
        {
            var executor = (IJavaScriptExecutor)GetDriver();

            for (var i = 0; i <= waitTime * 4; i++)
            {
                if (executor.ExecuteScript("return document.querySelector('div.loader')") == null)
                    return;
                Thread.Sleep(250);
            }

            throw new Exception($"Spinner is not disabled within {waitTime} seconds.");
        }

        /// <summary>
        /// Waits until loader is disabled.
        /// </summary>
        /// <param name="waitTime"></param>
        /// <exception cref="Exception"></exception>
        public static void WaitForLoader(int waitTime = 30)
        {
            var executor = (IJavaScriptExecutor)GetDriver();

            for (var i = 0; i <= waitTime * 4; i++)
            {
                if (executor.ExecuteScript("return document.querySelector('span.loading-indicator[style*=\"display: block\"]')") == null)
                    return;

                Thread.Sleep(250);
            }

            throw new Exception($"Bad connection: Spinner is not disabled within {waitTime} seconds.");
        }

        /// <summary>
        /// Waits until loader is disabled.
        /// </summary>
        /// <param name="waitTime"></param>
        /// <exception cref="Exception"></exception>
        public static void WaitForReactLoader(int waitTime = 30)
        {
            var executor = (IJavaScriptExecutor)GetDriver();

            for (var i = 0; i <= waitTime * 4; i++)
            {
                if (executor.ExecuteScript("return document.querySelector('svg.primary-button__loader-icon')") == null)
                    return;

                Thread.Sleep(250);
            }

            throw new Exception($"Bad connection: Spinner is not disabled within {waitTime} seconds.");
        }

        /// <summary>
        /// Waits spinner to disappear.
        /// </summary>
        /// <param name="timeout">Maximum waiting time.</param>
        public static void WaitForSpinner(int timeout = 15)
        {
            var executor = (IJavaScriptExecutor)GetDriver();

            for (var i = 0; i <= timeout * 2; i++)
            {
                Thread.Sleep(500);
                if (executor.ExecuteScript("return document.querySelector(\"div[class='spinner-overlay sp-grey visible']\")").IsNull())
                    return;
            }

            throw new Exception($"Bad connection: Spinner did not disabled within {timeout} seconds");
        }

        /// <summary>
        /// Waits for an element to visible.
        /// </summary>
        /// <param name="locator">The locator of the element</param>
        /// <param name="waitTime">Maximum waiting time</param>
        /// <param name="waitPageLoad"></param>
        public static By WaitElementVisible(By locator, int waitTime = 30, bool waitPageLoad = true)
        {
            if (waitPageLoad)
                WaitForPageUpdated();

            try
            {
                new WebDriverWait(GetDriver(), TimeSpan.FromSeconds(waitTime))
                    .Until(ExpectedConditions.ElementIsVisible(locator));
                return locator;
            }
            catch (WebDriverException)
            {
                throw new WebDriverException($"The element with locator -> {locator} <- is not visible for {waitTime} seconds.");
            }
        }

        public static By ElementVisibility(VisibilityType visibilityType, By locator)
        {
            switch (visibilityType)
            {
                case VisibilityType.Visibile: new WebDriverWait(GetDriver(), TimeSpan.FromSeconds(120)).Until(ExpectedConditions.ElementIsVisible(locator)); break;
                case VisibilityType.Invisible: new WebDriverWait(GetDriver(), TimeSpan.FromSeconds(120)).Until(ExpectedConditions.InvisibilityOfElementLocated(locator)); break;
            }
            return locator;
        }

        /// <summary>
        /// Waits for Window Handles count is expected.
        /// </summary>
        /// <param name="countWindowHandles">The count of Window Handles of browser</param>
        /// <param name="waitTime">Maximum waiting time</param>
        public static void WaitWindowHandles(int countWindowHandles, int waitTime = 5)
        {
            for (var i = 0; i < waitTime * 100; i++)
            {
                if (GetDriver().WindowHandles.Count == countWindowHandles)
                    return;
                Thread.Sleep(10);
            }
            throw new WebDriverException($"{countWindowHandles}-th browser tab did not visible for {waitTime} seconds");
        }

        /// <summary>
        /// Waits for an element to be clickable.
        /// </summary>
        /// <param name="locator">The locator of the element.</param>
        /// <param name="waitTime">Maximum waiting time.</param>
        public static By WaitElementClickable(By locator, int waitTime = 25)
        {
            try
            {
                new WebDriverWait(GetDriver(), TimeSpan.FromSeconds(waitTime)).Until(
                    ExpectedConditions.ElementToBeClickable(locator));
                return locator;
            }
            catch (WebDriverException)
            {
                throw new WebDriverException("The element did not visible and clickable for " + waitTime + " seconds");
            }
        }

        /// <summary>
        /// Waits for an element to be clickable.
        /// </summary>
        /// <param name="element">The locator of the element.</param>
        /// <param name="waitTime">Maximum waiting time.</param>
        public static IWebElement WaitElementClickable(IWebElement element, int waitTime = 25)
        {
            try
            {
                new WebDriverWait(GetDriver(), TimeSpan.FromSeconds(waitTime)).Until(
                    ExpectedConditions.ElementToBeClickable(element));
                return element;
            }
            catch (WebDriverException)
            {
                throw new WebDriverException("The element did not visible and clickable for " + waitTime + " seconds");
            }
        }

        /// <summary>
        /// Waits for an element to invisible.
        /// </summary>
        /// <param name="locator">The locator of the element</param>
        /// <param name="waitTime">Maximum waiting time</param>
        public static void WaitElementInvisible(By locator, int waitTime = 10)
        {
            try
            {
                new WebDriverWait(GetDriver(), TimeSpan.FromSeconds(waitTime))
                    .Until(ExpectedConditions.InvisibilityOfElementLocated(locator));
            }
            catch (WebDriverException)
            {
                throw new WebDriverException("The element is visible for " + waitTime + " seconds");
            }
        }

        #endregion

        #region JavaScriptMethods

        public static IList<string> GetElementInnerTextAsListByJs(By locator)
        {
            var regexLocator = new Regex("By.*: (.*)").Match(locator.ToString()).Groups[1].ToString();
            var jsString = $"return document.querySelector(\"{regexLocator}\").innerText";
            var str = GetDriver().ExecuteJavaScript<string>(jsString);

            return str.Split(new[] { "\r\n" }, StringSplitOptions.TrimEntries);
        }

        public static void WaitForElementUpdateViaJs(By locator, int timeout = 20)
        {
            var wait = new WebDriverWait(GetDriver(), TimeSpan.FromSeconds(timeout));
            wait.Until(driver =>
            {
                var script = @"
                var targetNode = document.querySelector(arguments[0]);
                if (!targetNode) return false;
                
                var observer = new MutationObserver(function(mutationsList, observer) {
                    observer.disconnect();
                    window.elementUpdated = true;
                });

                observer.observe(targetNode, { childList: true, subtree: true, characterData: true });
                return true;
            ";
                var cssSelector = locator.ToString().Replace("By.CssSelector: ", "");
                var result = (bool)((IJavaScriptExecutor)driver).ExecuteScript(script, cssSelector);

                // Wait for the flag to be set by the observer
                return result && (bool)((IJavaScriptExecutor)driver).ExecuteScript("return window.elementUpdated || false;");
            });
        }

        /// <summary>
        /// Checks does element contain element with locator.
        /// </summary>
        /// <param name="element"></param>
        /// <param name="locator"></param>
        /// <returns></returns>
        public static bool DoesElementContainElementViaJs(IWebElement element, By locator)
        {
            var regexLocator = new Regex("By.*: (.*)").Match(locator.ToString()).Groups[1].ToString();
            return !GetDriver().ExecuteJavaScript<object>(@"return (function(element, locator) { 
                  return element.querySelector(locator); })(arguments[0],arguments[1]);", element, regexLocator).IsNull();
        }

        /// <summary>
        /// Checks is element with locator present.
        /// </summary>
        /// <param name="locator"></param>
        /// <returns></returns>
        public static bool IsElementPresentInDomViaJs(By locator)
        {
            var regexLocator = new Regex("By.*: (.*)").Match(locator.ToString()).Groups[1].ToString();
            return !GetDriver().ExecuteJavaScript<object>(@"return (function(locator) 
                { return document.querySelector(locator); })(arguments[0]);", regexLocator).IsNull();
        }

        /// <summary>
        /// Checks is element with locator visible on page.
        /// Returns true only if element completely visible in the window.
        /// If element visible partially - returns false.
        /// </summary>
        /// <param name="locator"></param>
        /// <returns></returns>
        public static bool IsElementVisibleViaJs(By locator)
        {
            var stringLocator = locator.ToString().Replace("\'", "\"");
            var regexLocator = new Regex("By.*: (.*)").Match(stringLocator).Groups[1].ToString();
            var baseScript = @" function getElementByXPath(xpath) {
                                    return new XPathEvaluator()
                                    .createExpression(xpath)
                                    .evaluate(document, XPathResult.FIRST_ORDERED_NODE_TYPE)
                                    .singleNodeValue;
                                    }

                                function isInViewport(element) {
                                    if (element === null) {
                                        return false;
                                    }
                                    const rect = element.getBoundingClientRect();
                                    return (
                                        rect.top >= 0 &&
                                        rect.left >= 0 &&
                                        rect.bottom <= (window.innerHeight || document.documentElement.clientHeight) &&
                                        rect.right <= (window.innerWidth || document.documentElement.clientWidth)
                                    );
                                }";

            if (stringLocator.StartsWith("By.XPath"))
                baseScript += $"return isInViewport(getElementByXPath('{regexLocator}'))";
            else if (stringLocator.StartsWith("By.Id"))
                baseScript += $"return isInViewport(document.getElementById('{regexLocator}'))";
            else if (stringLocator.StartsWith("By.ClassName"))
                baseScript += $"return isInViewport(document.querySelector('[class=\"{regexLocator}\"]'))";
            else
                baseScript += $"return isInViewport(document.querySelector('{regexLocator}'))";

            return GetDriver().ExecuteJavaScript<bool>(baseScript);
        }

        /// <summary>
        /// Finds and clicks on element via JavaScriptExecutor.
        /// It finds element only by its ClassName.
        /// </summary>
        /// <param name="className">Element's 'class' attribute in DOM.</param>
        public static void FindAndClickOnElementByJs(string className)
        {
            WaitForReactLoader();
            ((IJavaScriptExecutor)GetDriver()).ExecuteScript($"document.getElementsByClassName(\"{className}\")[0].click();");
        }

        /// <summary>
        /// Finds elements by JavaScriptExecutor.
        /// </summary>
        /// <param name="locator">Works only with CSS selector.</param>
        /// <returns>List of Web Elements.</returns>
        public static List<IWebElement> FindElementsByJs(By locator)
        {
            var locatorAsString = new Regex("By.*: (.*)").Match(locator.ToString()).Groups[1];

            WaitForReactLoader();

            var elements = (IReadOnlyCollection<IWebElement>)((IJavaScriptExecutor)GetDriver())
                .ExecuteScript($"return document.querySelectorAll(\"{locatorAsString}\")");

            return elements.ToList();
        }

        /// <summary>
        /// Finds property of element by 'getComputedStyle' function.
        /// If you want to find Hex color, for example, use the 'background-color' property.
        /// </summary>
        /// <param name="element"></param>
        /// <param name="property"></param>
        /// <param name="pseudoElement">The pseudo element for which you want to find the property.
        /// Example: "':after'", "':before'"</param>
        /// <returns></returns>
        public static string GetComputedProperty(this IWebElement element, string property, string pseudoElement = null)
        {
            if (pseudoElement.IsNull())
                pseudoElement = "null";

            return GetDriver().ExecuteJavaScript<string>(@$"return (function(element) 
                        {{return window.getComputedStyle(element, {pseudoElement}).getPropertyValue('{property}')}})
                        (arguments[0]);", element);
        }

        /// <summary>
        /// Gets HTML code of current page as string.
        /// </summary>
        /// <returns></returns>
        public static string GetCurrentHtmlCodeOfPageAsString() =>
            GetDriver().ExecuteJavaScript<string>("return document.documentElement.outerHTML;");

        /// <summary>
        /// Clears and sets value into field via JS. It works faster than SendKeys, so it is recommended to use this method instead of SendKeys.
        /// Doesn't work with fields in React. 
        /// </summary>
        /// <param name="webElement"></param>
        /// <param name="text"></param>
        public static void ClearAndSetValueViaJs(IWebElement webElement, string text) =>
            ((IJavaScriptExecutor)GetDriver()).ExecuteScript(@"return (function(element, text) {
                        var maxlength = element.getAttribute('maxlength') === null
                            ? -1
                            : parseInt(element.getAttribute('maxlength'));
                        element.value = maxlength === -1
                            ? text
                            : text.length <= maxlength
                                ? text
                                : text.substring(0, maxlength);
                        return null;
                    })(arguments[0], arguments[1]);", webElement, text);

        /// <summary>
        /// Gets url by javascript.
        /// Can get url from Iframe.
        /// </summary>
        /// <returns></returns>
        public static string GetCurrentUrlByJavaScript() =>
            ((IJavaScriptExecutor)GetDriver()).ExecuteScript("return document.URL").ToString();

        public static void ClickElementByText(By locator, string text) => FindElements(locator).ToList().First(x => x.Text.ToLower().Trim() == text.ToLower().Trim()).Click();

        /// <summary>
        /// Clicks on element by locator using javascript.
        /// </summary>
        /// <param name="locator"></param>
        public static void ClickOnElementUsingJs(By locator)
        {
            var regexLocator = new Regex("By.*: (.*)").Match(locator.ToString()).Groups[1];
            GetDriver().ExecuteJavaScript($"$('{regexLocator}').click()");
        }

        /// <summary>
        /// Clicks on Web element using JavaScript.
        /// </summary>
        /// <param name="element"></param>
        public static void ClickOnElementUsingJS(IWebElement element) =>
            GetDriver().ExecuteJavaScript("arguments[0].click();", element);

        public static void ClearWebStorage(StorageType type)
             => (GetDriver() as IJavaScriptExecutor).ExecuteScript($"{type}.clear();");

        public static string GetDataFromWebStorage(StorageType type, string key, int timeoutInSeconds = 60)
        {
            var jsExecutor = (IJavaScriptExecutor)GetDriver();
            Stopwatch stopwatch = new();
            stopwatch.Start();

            while (true)
            {
                if (stopwatch.Elapsed.TotalSeconds >= timeoutInSeconds)
                {
                    break;
                }

                Thread.Sleep(100);
                try
                {
                    if ((bool)jsExecutor.ExecuteScript($"return {type}.getItem('{key}') !== null;"))
                    {
                        stopwatch.Stop();
                        return GetDriver().ExecuteJavaScript<string>($"return {type}.getItem('{key}');");
                    }

                }
                catch (Exception ex)
                {
                    stopwatch.Stop();
                    throw new Exception(ex.Message, ex.InnerException);
                }
            }

            stopwatch.Stop();
            return null;
        }

        //[MethodImpl(MethodImplOptions.Synchronized)]
        public static void SetDataToWebStorage(StorageType type, string key, object value)
        {
            key = key.IsNullOrEmpty() ? "askme-platform" : key;

            (GetDriver() as IJavaScriptExecutor).ExecuteScript($"{type}.setItem('{key}', '{value}');");
        }

        public static bool IsDataInWebStorageExist(StorageType type, string key)
        {
            var script = @"function isDataExists(type, key) {
                if (typeof(Storage) !== 'undefined')
                {
                    // Storage поддерживается
                    if (type.getItem(key) !== null)
                    {
                        return true;
                    }
                    else
                    {
                        return false;
                    }
                }
                else
                {
                    // localStorage не поддерживается
                    return false;
                }
            }";

            script += $" return isDataExists({type}, '{key}')";

            return GetDriver().ExecuteJavaScript<bool>(script);
        }

        #endregion
    }
}