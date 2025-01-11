using System.Runtime.CompilerServices;
using Allure.Commons;
using AT_Menora.Core.Constants;
using AT_Menora.Core.WorkWithCore;
using AT_Menora.HelperProject;
using AT_Menora.HelperProject.Context;
using NUnit.Framework.Interfaces;
using OpenQA.Selenium;
using TechTalk.SpecFlow;

namespace AT_Menora.Core.Hooks
{
    [TestFixture]
    [Binding]
    public class AllureHooks : TechTalk.SpecFlow.Steps
    {
        readonly ScenarioContext _localContext;

        public AllureHooks(ScenarioContext context) =>
            _localContext = context;

        string _path = "";
        TextWriter _dualOutput;

        [BeforeStep(Order = int.MinValue)]
        [MethodImpl(MethodImplOptions.Synchronized)]
        public void AllureBeforeStepHook()
        {
            if (null != _localContext) 
                _dualOutput?.WriteLine("\n" + _localContext.StepContext.StepInfo.Text);
        }

        [AfterStep]
        public void AfterStepScreenShotHook()
        {
            if (FeatureDictionary.Current.ContainsKey(Context.WebDriver)
              && !_localContext.StepContext.StepInfo.Text.ToUpper().Contains("(API)"))
                try
                {
                    if (null != AllureLifecycle.Instance)
                        AllureLifecycle.Instance.AddAttachment(MakeScreenShot());
                }
                catch (Exception ex)
                {
                    Logger.Info(ex.Message);
                }
        }

        [BeforeScenario(Order = int.MinValue)]
        [MethodImpl(MethodImplOptions.Synchronized)]
        public void AllureLoggingBeforeHook()
        {
            try
            {
                _dualOutput = ConsoleFileOutput.Instance;
                Console.SetOut(_dualOutput);
            }
            catch (IOException e)
            {
                var errorWriter = Console.Error;
                errorWriter.WriteLine(e.Message);
            }
        }

        [AfterScenario(Order = int.MinValue)]
        [MethodImpl(MethodImplOptions.Synchronized)]
        public void AfterScenarioTestStatusHook()
        {
            try
            {
                if (_dualOutput != null)
                {
                    _path = ((ConsoleFileOutput)_dualOutput).GetThreadConsoleLog();
                    ((ConsoleFileOutput)_dualOutput).DisposeThread();
                    if (File.Exists(_path))
                    {
                        AllureLifecycle.Instance.AddAttachment("Console Output : ", "text/xml", File.ReadAllBytes(_path));
                        File.Delete(_path);
                    }
                }

                AllureLifecycle.Instance.UpdateTestCase(tc =>
                {
                    tc.name = TestContext.CurrentContext.Test.Name; //In order to have different tests in report
                    tc.historyId = TestContext.CurrentContext.Test.FullName; // or    Guid.NewGuid().ToString()
                });

                var testStatus = TestContext.CurrentContext.Result.Outcome.Status;

                if (((TestResult)_localContext.Values.ElementAt(1))
                    .steps.ElementAt(0)
                    .name.ToLower()
                    .Equals("given  not automated scenario"))
                    AllureLifecycle.Instance.StopTestCase(x => x.status = Status.broken);
                else if (_localContext.TestError != null)
                    switch (testStatus)
                    {
                        case TestStatus.Failed:
                            AllureLifecycle.Instance.StopTestCase(x => x.status = Status.failed);
                            break;
                        case TestStatus.Skipped:
                        case TestStatus.Inconclusive:
                            AllureLifecycle.Instance.StopTestCase(x => x.status = Status.skipped);
                            break;
                    }
            }
            catch (Exception e)
            {
                Logger.Error(e.Message);
            }
        }

        private string MakeScreenShot()
        {
            var screenShotTempDirectory = AppDomain.CurrentDomain.BaseDirectory + @"tmp\";

            if (Directory.Exists(screenShotTempDirectory))
                Directory.Delete(screenShotTempDirectory, true);

            Directory.CreateDirectory(screenShotTempDirectory);

            string screenShotFileName;
            var title = _localContext.StepContext.StepInfo.Text.Replace('\\', '_').Replace('/', '_');
            var dateTime = DateTime.Now.ToString("yyyy-MM-dd-HH_mm_ss");

            if (Path.Combine(screenShotTempDirectory, title + dateTime).Length > 255)
                screenShotFileName = Path.Combine(screenShotTempDirectory, title)[..(255 - dateTime.Length)] + dateTime;
            else
                screenShotFileName = Path.Combine(screenShotTempDirectory, title + dateTime);

            screenShotFileName = screenShotFileName.Replace(' ', '_').Replace('\'', '_') + ".jpeg";
            var upperTitle = title.ToUpper();

            if (!upperTitle.Contains("(API)")
                && !upperTitle.Contains("(SQL)")
                && FeatureDictionary.TryGetValue<IWebDriver>(Context.WebDriver, out var browser)
                && (upperTitle.Contains("(GUI)") || upperTitle.Contains("(PROD)") || upperTitle.Contains("(UNIVERSAL)")))
            {
                browser.Manage().Window.Maximize();
                var screenShot = ((ITakesScreenshot)browser).GetScreenshot();
                screenShot.SaveAsFile(screenShotFileName);
            }

            return screenShotFileName;
        }
    }
}