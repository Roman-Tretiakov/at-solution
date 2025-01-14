using AT_Menora.Core.Api.Methods;
using AT_Menora.Core.Constants;
using AT_Menora.Core.Models;
using AT_Menora.Core.WorkWithCore;
using AT_Menora.HelperProject;
using AT_Menora.HelperProject.Context;
using AT_Menora.Implementations.EntitiesConfig;
using System.Runtime.CompilerServices;
using TechTalk.SpecFlow;

namespace AT_Menora.Core.Hooks
{
    [Binding]
    public sealed class ApiHooks : TechTalk.SpecFlow.Steps
    {
        private const string TagName = "Api";
        private static readonly List<string> AdminNames = new();

        [BeforeFeature]
        [MethodImpl(MethodImplOptions.Synchronized)]
        public static void BeforeFeature(FeatureContext featureContext)
        {
            if (HasFeatureTag(featureContext, TagName))
            {
                var tags = featureContext.FeatureInfo.Tags;

                foreach (var tag in tags.Where(t => t.Contains("admin", StringComparison.OrdinalIgnoreCase)))
                {
                    object lockedEntity = UseEntity.LockEntityInDb<Admin>(EntityRole.Admin);

                    if (lockedEntity != null)
                    {
                        var accessToken = BackEndRequestsMethods.GetToken(lockedEntity).ToString();
                        var entityName = ((dynamic)lockedEntity).Name;

                        switch (lockedEntity)
                        {
                            case Admin:
                                FeatureDictionary.Add(Context.SuperAdminAccessToken, accessToken);
                                FeatureDictionary.Add(Context.CurrentAdmin, lockedEntity);
                                break;

                        }

                        AdminNames.Add(entityName);
                    }
                }
            }
        }

        [AfterFeature]
        [MethodImpl(MethodImplOptions.Synchronized)]
        public static void AfterFeature(FeatureContext featureContext)
        {
            if (HasFeatureTag(featureContext, TagName))
            {
                foreach (var name in AdminNames)
                {
                    switch (name)
                    {                   
                        case { } when name.Contains("super", StringComparison.OrdinalIgnoreCase):
                            UseEntity.UnLockEntityInDbByName(EntityRole.Admin, name);
                            FeatureDictionary.Delete(Context.SuperAdminAccessToken);
                            break;

                        default:
                            Logger.Warning($"The name: '{name}' is not respond to super or brand admin name. ");
                            break;
                    }
                }

                AdminNames.Clear();
            }
        }

        private static bool HasFeatureTag(FeatureContext featureContext, string tagName)
        {
            return featureContext.FeatureInfo.Tags.Contains(tagName);
        }
    }
}
