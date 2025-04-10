using AT_Menora.HelperProject.Context;
using OpenQA.Selenium;
using OpenQA.Selenium.Chrome;
using OpenQA.Selenium.Edge;
using OpenQA.Selenium.Firefox;
using OpenQA.Selenium.IE;
using OpenQA.Selenium.Support.Extensions;
using WebDriverManager;
using WebDriverManager.DriverConfigs.Impl;
using WebDriverManager.Helpers;

namespace AT_Menora.HelperProject
{
    public static class WebDriverHelper
    {
        private static readonly string _pathToSolution = FileHelper.GetPathToSolutionRoot();

        /// <summary>
        /// Creates WebDiver instance.
        /// Browser will got from TestContext or use chrome.
        /// </summary>
        /// <returns></returns>
        /// <exception cref="ArgumentException"></exception>
        public static IWebDriver CreateWebDriver()
        {
            var browserType = TestContext.Parameters.Get("browser") ?? "chrome";
            var externalOptions = (TestContext.Parameters.Get("externalOptions") ?? "").Split(';');

            IWebDriver driver;

            switch (browserType.ToLower())
            {
                case "":
                case "default":
                case "chrome":
                    var chromeOptions = new ChromeOptions();
                    //chromeOptions.AddArguments("chrome.switches", "--disable-extensions --disable-extensions-file-access-check --disable-extensions-http-throttling --disable-infobars");

                    // TODO delete if all is fine
                    //var path = $"{_pathToSolution}DownloadedFiles\\ThreadNumber{Thread.CurrentThread.ManagedThreadId}";
                    var path = Path.Combine(_pathToSolution, "DownloadedFiles", $"ThreadNumber{Environment.CurrentManagedThreadId}");

                    FeatureDictionary.Current["folderPath"] = path;
                    foreach (var externalOption in externalOptions)
                        if (externalOption != "" && externalOption != "--headless")
                            chromeOptions.AddArguments(externalOption);

                    chromeOptions.AddArguments("--browser.download.folderList=2");
                    chromeOptions.AddArguments("--browser.helperApps.neverAsk.saveToDisk");
                    chromeOptions.AddArguments("--browser.download.dir=" + path);
                    //chromeOptions.AddArguments("--headless"); //данная настройка отключает графическое представление браузера, что экономит время выполнения теста
                    chromeOptions.AddArgument("--window-size=1920,1080"/*"--start-maximized"*/);
                    chromeOptions.AddArgument("--test-type=ui");
                    chromeOptions.AddArgument("--disable-dev-shm-usage");
                    chromeOptions.AddExcludedArgument("enable-automation");
                    chromeOptions.AddUserProfilePreference("credentials_enable_service", false);
                    chromeOptions.AddUserProfilePreference("profile.password_manager_enabled", false);
                    chromeOptions.AddUserProfilePreference("safebrowsing.enabled", true);
                    chromeOptions.AddUserProfilePreference("download.default_directory", path);

                    new DriverManager().SetUpDriver(new ChromeConfig(), VersionResolveStrategy.Latest);
                    driver = new ChromeDriver(ChromeDriverService.CreateDefaultService(), chromeOptions, TimeSpan.FromMinutes(3));
                    driver.Manage().Timeouts().AsynchronousJavaScript = TimeSpan.FromMinutes(5);

                    if (!new DirectoryInfo(path).Exists)
                        Directory.CreateDirectory(path);

                    FeatureDictionary.Current["numberOfFilesBeforeTestRun"] = Directory.GetFiles(path).Length;
                    break;
                case "firefox":
                    new DriverManager().SetUpDriver(new FirefoxConfig());
                    driver = new FirefoxDriver();
                    driver.Manage().Window.Maximize();
                    break;
                case "edge":
                    new DriverManager().SetUpDriver(new EdgeConfig());
                    driver = new EdgeDriver();
                    driver.Manage().Window.Maximize();
                    break;
                case "ie":
                    new DriverManager().SetUpDriver(new InternetExplorerConfig());
                    driver = new InternetExplorerDriver();
                    driver.Manage().Window.Maximize();
                    break;
                default:
                    throw new ArgumentException($"Browser with name {browserType} not supported");
            }

            driver.Manage().Timeouts().ImplicitWait = TimeSpan.FromSeconds(7);
            driver.Manage().Timeouts().PageLoad = TimeSpan.FromSeconds(60);
            //driver.Manage().Timeouts().AsynchronousJavaScript = TimeSpan.FromSeconds(15);

            return driver;
        }

        /// <summary>
        /// Closes all WebDriver instances.
        /// </summary>
        public static void CloseAllWebDrivers()
        {
            foreach (var entry in FeatureDictionary.All.Where(entry => entry.Value.ContainsKey("webDriver")))
                CloseWebDriver((IWebDriver)entry.Value["webDriver"]);
        }

        /// <summary>
        /// Closes WebDriver instance with Quit method.
        /// </summary>
        /// <param name="webDriver"></param>
        public static void CloseWebDriver(IWebDriver webDriver) =>
            webDriver.Quit();

        /// <summary>
        /// Opens new empty tab, closes all tabs, deletes all cookies, switches to empty tab.
        /// </summary>
        /// <param name="webDriver"></param>
        public static void AfterScenario(IWebDriver webDriver)
        {
            // Open new empty tab.
            webDriver.ExecuteJavaScript("window.open('');");

            // Close all tabs but one tab and delete all cookies.
            for (var tabs = webDriver.WindowHandles; tabs.Count > 1; tabs = webDriver.WindowHandles)
            {
                webDriver.SwitchTo().Window(tabs[0]);
                webDriver.Manage().Cookies.DeleteAllCookies();
                webDriver.Close();
            }

            // Switch to empty tab.
            webDriver.SwitchTo().Window(webDriver.WindowHandles[0]);
        }
    }
}