using System.Collections.Generic;
using System.Linq;
using System.Reflection;
using Microsoft.Xna.Framework;
using HarmonyLib;
using Barotrauma;
using Barotrauma.Extensions;
using Barotrauma.Items.Components;

namespace SimulacrumNoCollision
{
    partial class SimulacrumNoCollisionPatch : IAssemblyPlugin
    {
        private const string harmony_id = "BlackMagic.SimulacrumNoCollision";
        private readonly Harmony harmony;

        private static readonly Identifier[] AlwaysIgnoredSpecies = new[] { "illusion_chimera".ToIdentifier() };
        private static readonly Identifier[] AlwaysIgnoredSpeciesFlight = new[] { "illusion_chimera".ToIdentifier() };

        private static bool IsAlwaysIgnoredCreature(Character character)
        {
            return character != null && AlwaysIgnoredSpecies.Contains(character.SpeciesName);
        }

        private static bool IsAlwaysIgnoredCreatureFlight(Character character)
        {
            return character != null && AlwaysIgnoredSpeciesFlight.Contains(character.SpeciesName);
        }

        public SimulacrumNoCollisionPatch()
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

        [HarmonyPatch(typeof(Projectile))]
        [HarmonyPatch(nameof(Projectile.ShouldIgnoreCharacterCollision))]
        public static class Patch_ShouldIgnoreCharacterCollision
        {
            static void Postfix(ref bool __result, Projectile __instance, Character character)
            {
                if (__result) { return; }
                Character shooter = __instance?.User ?? __instance?.Attacker;
                if (IsAlwaysIgnoredCreature(character))
                {
                    if (shooter.CharacterHealth.GetAfflictionStrength("slow", "simulacrum", true) > 0)
                    {
                        shooter.CharacterHealth.ReduceAfflictionOnAllLimbs("simulacrum", 0.07f);
                    }

                    __result = true;
                }
                else if (character.CharacterHealth.GetAfflictionStrength("slow", "flightimmunity", true) > 0)
                {
                    __result = true;
                }
            }
        }

        [HarmonyPatch(typeof(Character), nameof(Character.DamageLimb))]
        public static class Patch_DamageLimb
        {
            static bool Prefix(Character __instance, Limb hitLimb, ref AttackResult __result)
            {
                if (!IsAlwaysIgnoredCreature(__instance)) { return true; }
                if (__instance.CharacterHealth.GetAfflictionStrength("slow", "flightimmunity", true) == 0) { return true; }

                __result = new AttackResult(new List<Affliction>(), hitLimb);
                return false;
            }
        }
    }
}
