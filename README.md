# projet_stage

Application camera photo + video + recup des coordonnées

ligne 0->113 : partie initialisation de la camera ( resolution/ btn rouge pour indiquer le record video/ autorisation gps pour coordonnée etc... )

117 -> 156 : Partie record video ( start/stop/ changement d'état du btn en rouge ou blanc)

158->157 : partie photo

180-> 238 : sauvegarde dans la gallerie du telephone des video et des photo 
(fonction saveVideoToDCIM/savePhotoToDCIM, le DCIM étant le dossier android dans le lequel sont enregistrer les images/video de la gallerie)
DCIM : 🚀Digital Camera IMage 

ligne 242: Vue et style de l'application

Voir le dossier imagesCoordonnée


flutter run = lance appli (ne fonctionne pas depuis le terminal de l'IDE, a lancer depuis un terminal windows)
flutter devices = montre tout les appareils
