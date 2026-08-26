using System.Collections.Generic;
using System.Linq;
using System.Reflection;
using Microsoft.Xna.Framework;
using HarmonyLib;
using Barotrauma;
using Barotrauma.Extensions;
using Barotrauma.Items.Components;

namespace IllusionBeacon
{
    partial class IllusionBeaconPatch : IAssemblyPlugin
    {
        private const string harmony_id = "BlackMagic.IllusionBeacon";
        private readonly Harmony harmony;

        public IllusionBeaconPatch()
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

        [HarmonyPatch(typeof(Level), nameof(Level.CreateBeaconStation))]
        public static class Patch_CreateBeaconStation
        {
            private const string BeaconSubPath = "LocalMods/BlackMagic/headspace.sub";

            static void Postfix(Level __instance)
            {
                if (__instance == null) { return; }

                foreach (Submarine existing in Submarine.Loaded)
                {
                    if (existing?.Info?.FilePath == BeaconSubPath)
                    {
                        return;
                    }
                }

                SubmarineInfo info = new SubmarineInfo(BeaconSubPath);
                Submarine beacon = Submarine.Load(info, false, IdRemap.DiscardId);
                if (beacon == null) { return; }

                beacon.SetPosition(new Vector2(-10000, __instance.StartPosition.Y));
            }
        }
    }
}