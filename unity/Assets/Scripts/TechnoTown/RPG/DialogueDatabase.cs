using System;
using System.Collections.Generic;

namespace TechnoTown.RPG
{
    [Serializable]
    public class DialogueLine
    {
        public string speaker;
        public string text;
        public string[] choices; // optional; if null/empty it's a linear line
        public int[] choiceNext; // index of next line per choice, -1 = end
        public int next = -1; // for linear
        public string grantItemId;
        public string grantItemLabel;
        public string startMissionId;
        public string completeMissionId;
        public string flagRequired;
        public string flagSet;
    }

    [Serializable]
    public class DialogueDef
    {
        public string id;
        public string title;
        public DialogueLine[] lines;
    }

    public static class DialogueDatabase
    {
        public static readonly Dictionary<string, DialogueDef> All = new Dictionary<string, DialogueDef>();

        static DialogueDatabase()
        {
            // MISSION 1 - Lampadaire (chaîne d'énergie) - PNJ: Technicienne Léa
            Register(new DialogueDef
            {
                id = "npc_lea_intro",
                title = "Technicienne Léa",
                lines = new[]
                {
                    new DialogueLine { speaker="Léa (technicienne)", text="Bonjour ! Je suis Léa, technicienne de la ville. Le lampadaire du carrefour est en panne : les habitants se plaignent, la nuit c'est dangereux.", next=1 },
                    new DialogueLine { speaker="Léa (technicienne)", text="Ta mission : identifier comment le lampadaire fonctionne (sa chaîne d'énergie) puis remettre les blocs dans le bon ordre pour le réparer.", next=2 },
                    new DialogueLine { speaker="Léa (technicienne)", text="Objectif d'apprentissage : comprendre la fonction d'usage d'un objet et sa chaîne d'énergie (alimenter, distribuer, convertir, transmettre).", next=3 },
                    new DialogueLine { speaker="Toi", text="Je prends la mission !", choices=new[]{"Accepter la mission","Pas maintenant"}, choiceNext=new[]{4,-1} },
                    new DialogueLine { speaker="Léa (technicienne)", text="Super. Prends cette carte technique, elle t'aidera. Va voir le lampadaire au carrefour et lance le diagnostic.", grantItemId="carte_energie", grantItemLabel="Carte technique : chaîne d'énergie", startMissionId="m1_lampadaire", next=5 },
                    new DialogueLine { speaker="Léa (technicienne)", text="Indice : demande-toi d'où vient l'énergie, comment elle circule, ce qui la transforme, et ce qui produit la lumière.", next=-1 },
                }
            });

            Register(new DialogueDef
            {
                id = "npc_lea_done",
                title = "Technicienne Léa",
                lines = new[]
                {
                    new DialogueLine { speaker="Léa (technicienne)", text="Bravo ! Le lampadaire éclaire à nouveau le carrefour. Tu as identifié la fonction d'usage (éclairer) et remis la chaîne d'énergie en ordre.", next=1 },
                    new DialogueLine { speaker="Léa (technicienne)", text="À retenir : ALIMENTER (réseau électrique) -> DISTRIBUER (interrupteur/câbles) -> CONVERTIR (ampoule/LED) -> TRANSMETTRE (luminaire diffuse la lumière).", next=2 },
                    new DialogueLine { speaker="Léa (technicienne)", text="Grâce à toi, la ville est plus sûre. D'autres habitants ont besoin d'aide !", next=-1 },
                }
            });

            // MISSION 2 - Point de collecte (matériaux/besoin) - PNJ: Adjoint Malik
            Register(new DialogueDef
            {
                id = "npc_malik_intro",
                title = "Adjoint au maire Malik",
                lines = new[]
                {
                    new DialogueLine { speaker="Malik (adjoint)", text="Ingénieur·e, on a un souci : le point de collecte du quartier déborde. Les habitants ne savent pas où déposer quoi.", next=1 },
                    new DialogueLine { speaker="Malik (adjoint)", text="Il faut choisir la bonne solution de collecte en tenant compte des matériaux et des contraintes (place, coût, facilité d'usage).", next=2 },
                    new DialogueLine { speaker="Malik (adjoint)", text="Objectif d'apprentissage : relier un besoin à une solution technique adaptée, en prenant en compte les matériaux/propriétés et les contraintes.", next=3 },
                    new DialogueLine { speaker="Toi", text="Je m'en occupe.", choices=new[]{"Accepter la mission","Pas maintenant"}, choiceNext=new[]{4,-1} },
                    new DialogueLine { speaker="Malik (adjoint)", text="Voici le cahier des charges simplifié. Va au point de collecte pour configurer la solution.", grantItemId="cdc_collecte", grantItemLabel="Cahier des charges : collecte", startMissionId="m2_collecte", next=5 },
                    new DialogueLine { speaker="Malik (adjoint)", text="Indice : pense à la fonction d'usage (collecter/trier) et aux contraintes (résistant dehors, pas trop cher, facile à comprendre).", next=-1 },
                }
            });

            Register(new DialogueDef
            {
                id = "npc_malik_done",
                title = "Adjoint au maire Malik",
                lines = new[]
                {
                    new DialogueLine { speaker="Malik (adjoint)", text="Excellent ! Le point de collecte est fonctionnel et les habitants s'y retrouvent.", next=1 },
                    new DialogueLine { speaker="Malik (adjoint)", text="À retenir : une solution technique répond à un besoin en respectant des contraintes. Le choix des matériaux dépend de leurs propriétés (résistance, masse, coût…).", next=2 },
                    new DialogueLine { speaker="Malik (adjoint)", text="La ville devient plus propre grâce à ta décision.", next=-1 },
                }
            });

            // MISSION 3 - Carrefour sécurisé (chaîne d'information) - PNJ: Riveraine Nora
            Register(new DialogueDef
            {
                id = "npc_nora_intro",
                title = "Nora (riveraine)",
                lines = new[]
                {
                    new DialogueLine { speaker="Nora (riveraine)", text="Bonjour… ce carrefour est dangereux pour traverser. Les voitures ne s'arrêtent pas et on ne voit pas bien les piétons.", next=1 },
                    new DialogueLine { speaker="Nora (riveraine)", text="On a besoin d'une solution pour sécuriser le passage. Mais il faut choisir quelque chose d'adapté : pas trop cher, visible, et qui fonctionne quand un piéton attend.", next=2 },
                    new DialogueLine { speaker="Nora (riveraine)", text="Objectif d'apprentissage : analyser un besoin et configurer une chaîne d'information simple (acquérir, traiter, communiquer) pour déclencher une action.", next=3 },
                    new DialogueLine { speaker="Toi", text="Je vais analyser le problème.", choices=new[]{"Accepter la mission","Pas maintenant"}, choiceNext=new[]{4,-1} },
                    new DialogueLine { speaker="Nora (riveraine)", text="Merci ! Voici un plan du carrefour. Va au panneau du carrefour pour configurer le système.", grantItemId="plan_carrefour", grantItemLabel="Plan du carrefour", startMissionId="m3_carrefour", next=5 },
                    new DialogueLine { speaker="Nora (riveraine)", text="Indice : un système intelligent capte une info (bouton/capteur), la traite (programme), puis agit (feu/ signal).", next=-1 },
                }
            });

            Register(new DialogueDef
            {
                id = "npc_nora_done",
                title = "Nora (riveraine)",
                lines = new[]
                {
                    new DialogueLine { speaker="Nora (riveraine)", text="Merci ! Le passage est enfin sécurisé. On voit bien quand traverser.", next=1 },
                    new DialogueLine { speaker="Nora (riveraine)", text="À retenir : la chaîne d'information ACQUÉRIR (capteur/bouton) -> TRAITER (programme/automate) -> COMMUNIQUER (feu/signal) permet de répondre au besoin de sécurité.", next=2 },
                    new DialogueLine { speaker="Nora (riveraine)", text="Tu as rendu le quartier plus sûr pour tout le monde.", next=-1 },
                }
            });

            // Generic
            Register(new DialogueDef
            {
                id = "npc_default",
                title = "Habitant·e",
                lines = new[] { new DialogueLine { speaker="Habitant·e", text="Bonjour ! Belle journée pour améliorer la ville.", next=-1 } }
            });
        }

        private static void Register(DialogueDef def) { All[def.id] = def; }
        public static DialogueDef Get(string id) => All.TryGetValue(id, out var d) ? d : All["npc_default"];
    }
}

