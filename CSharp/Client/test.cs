using System;
using System.Reflection;
using HarmonyLib;
using Barotrauma;
using Barotrauma.Items.Components;

namespace UpdateObstructVisionMod
{
    class UpdateObstructVisionPatch : IAssemblyPlugin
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
                    typeof(UpdateObstructVisionPatch).GetMethod(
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

            if (rightHandItem != null && rightHandItem.Name == "Observe" && PlayerInput.PrimaryMouseButtonHeld() == true)
            {
                Barotrauma.Lights.LightManager.ViewTarget = null;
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
