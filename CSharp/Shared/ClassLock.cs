using System.Collections.Generic;
using System.Linq;
using System.Reflection;
using Microsoft.Xna.Framework;
using HarmonyLib;
using Barotrauma;
using Barotrauma.Extensions;
using Barotrauma.Items.Components;

namespace ClassLock
{
    partial class ClassLockPatch : IAssemblyPlugin
    {
        private const string harmony_id = "BlackMagic.ClassLock";
        private readonly Harmony harmony;

        public ClassLockPatch()
        {
            harmony = new Harmony(harmony_id);
        }

        public void Initialize()
        {
            harmony.PatchAll(Assembly.GetExecutingAssembly());
        }

        public void OnLoadCompleted() { }
        public void PreInitPatching() { }

        public void Dispose()
        {
            harmony.UnpatchSelf();
        }

        private static readonly Identifier[][] ExclusiveTalentGroups =
        {
            new[] { "allegiance_amon", "amon_reckless", "amon_selfsufficient", "amon_nightlord", "amon_jovianbloodline" }.Select(s => s.ToIdentifier()).ToArray(),
            new[] { "allegiance_illusionist", "illusionist_masterofthecraft", "illusionist_strongmind", "illusionist_forgettable", "illusionist_illusionaryservant" }.Select(s => s.ToIdentifier()).ToArray(),
        };

        [HarmonyPatch(typeof(Character), nameof(Character.GiveTalent), new[] { typeof(Identifier), typeof(bool) })]
        public static class Patch_GiveTalent_Exclusive
        {
            static bool Prefix(Character __instance, Identifier talentIdentifier, ref bool __result)
            {
                foreach (var group in ExclusiveTalentGroups)
                {
                    if (!group.Contains(talentIdentifier)) { continue; }
                    foreach (var other in ExclusiveTalentGroups)
                    {
                        if (other == group) { continue; }
                        if (other.Any(t => __instance.HasTalent(t)))
                        {
                            __result = false;
                            return false;
                        }
                    }
                }
                return true;
            }
        }
    }
}
