using System;
using System.Reflection;
using HarmonyLib;
using Barotrauma;
using Barotrauma.Items.Components;
using Microsoft.Xna.Framework;
using System.Reflection.PortableExecutable;

namespace ObserveNoFog
{
    class ObserveNoFogPatch : IAssemblyPlugin
    {
        public Harmony harmony;

        public void Initialize()
        {
            harmony = new Harmony("BlackMagic.ObserveNoFog");

            harmony.Patch(
                original: typeof(Barotrauma.Lights.LightManager).GetMethod(
                    "RenderLightMap",
                    BindingFlags.Public | BindingFlags.Instance
                ),
                prefix: new HarmonyMethod(
                    typeof(ObserveNoFogPatch).GetMethod(
                        "RenderLightMap",
                        BindingFlags.Public | BindingFlags.Static
                    )
                )
            );
        }

        public static void RenderLightMap(Barotrauma.Lights.LightManager __instance)
        {
            if (Character.Controlled == null)
                return;
            
            Item rightHandItem = Character.Controlled.Inventory.GetItemInLimbSlot(InvSlotType.RightHand);

            if (rightHandItem != null && (rightHandItem.Name == "Observe" || rightHandItem.Name == "Dominus Observe") && PlayerInput.PrimaryMouseButtonHeld() == true)
            {
                Barotrauma.Lights.LightManager.ViewTarget = null;
            }

            if (Character.Controlled.Name == "Dom Cobb")
            {
                __instance.AmbientLight = Color.White;
                __instance.LightingEnabled = false;
                __instance.LosEnabled = true;
            }
            else
            {
                __instance.LightingEnabled = true;
                __instance.LosEnabled = true;
            }


        }

        public void OnLoadCompleted() { }

        public void PreInitPatching() { }

        public void Dispose()
        {
            harmony.UnpatchSelf();
            harmony = null;
        }
    }
}
