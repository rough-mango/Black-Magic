using System.Collections.Generic;
using System.Linq;
using System.Reflection;
using Microsoft.Xna.Framework;
using HarmonyLib;
using Barotrauma;
using Barotrauma.Extensions;
using Barotrauma.Items.Components;

namespace EurusFlight
{
    partial class EurusFlightPatch : IAssemblyPlugin
    {
        private const string harmony_id = "BlackMagic.EurusFlight";
        private readonly Harmony harmony;

        public EurusFlightPatch()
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

        [HarmonyPatch(typeof(FishAnimController), "UpdateAnim")]
        public static class Patch_ForceSwim
        {
            static void Prefix(FishAnimController __instance)
            {
                Character character = __instance.Character;
                if (character == null) { return; }
                if (character.SpeciesName != "flightorb".ToIdentifier() && character.SpeciesName != "matosade_worm".ToIdentifier()) { return; }

                __instance.inWater = true;
                __instance.headInWater = true;
                __instance.forceNotStanding = true;
                __instance.forceStanding = false;
                __instance.onGround = false;
                __instance.levitatingCollider = false;
            }
        }

        [HarmonyPatch(typeof(AnimController), "get_IsMovingBackwards")]
        public static class Patch_NeverBackwards
        {
            static void Postfix(AnimController __instance, ref bool __result)
            {
                if (__instance?.Character == null) { return; }
                if (__instance.Character.SpeciesName != "flightorb".ToIdentifier() && __instance.character.SpeciesName != "matosade_worm".ToIdentifier()) { return; }
                __result = false;
            }
        }
    }
}
