import 'dart:io';
import 'package:camera/camera.dart';
import 'package:geolocator/geolocator.dart';
import 'package:media_scanner/media_scanner.dart';
import 'package:path/path.dart' as path;


class PhotoService {
  final CameraController controller;
  PhotoService(this.controller);


  //fonction de prise de photo
  Future<void> takePhoto({
    required Future<void> initializeControllerFuture,
    required Future<Position> Function() getCurrentPosition,
    required Future<void> Function(String path) savePhotoToDCIM,
})async {
    try {
      await initializeControllerFuture;

      final XFile image = await controller.takePicture();

      if(image != null){
        final Position position = await getCurrentPosition();
        print('Photo prise à : ${image.path}');
        print('Coordonnées : ${position.latitude}, ${position.longitude}');
      }

      print('Photo sauvegardé : ${image.path}');
      await savePhotoToDCIM(image.path);
    }catch (e, stacktrace) {
      print('Erreur lors de la prise de photo : $e');
      print(stacktrace);
    }
  }

  //sauvegarde photo dans le dossier dcim de l'android
  Future<void> savePhotoToDCIM(String photoPath) async {
    final File sourceFile =  File(photoPath);

    //dossier officiel DCIM sur android
    final Directory dcimDossier = Directory('/storage/emulated/0/DCIM/Camera');

    //verif de l'existance du dossier dcim
    if(!await dcimDossier.exists()){
      await dcimDossier.create(recursive: true);
    }

    //new name du fichier
    final String newFileName = 'photo_${DateTime.now().millisecondsSinceEpoch}.jpeg';

    final String newPath = path.join(dcimDossier.path, newFileName);

    //copie dans le dossier dcim
    final newFile = await sourceFile.copy(newPath);

    //actualisation de la gallerie
    await MediaScanner.loadMedia(path: newFile.path);

    print('✅ Photo enregistrée dans : ${newFile.path}');


  }


}