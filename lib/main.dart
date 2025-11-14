import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:path/path.dart' as path;

import 'services/photo.dart';

// geolocator pour geolocaliser la photo
import 'package:geolocator/geolocator.dart';


import 'dart:io';
import 'package:media_scanner/media_scanner.dart';


//variable liste des cameras dispo sur le telephone
late List<CameraDescription> cameras;

Future<void> main() async {

  //init binding flutter
  WidgetsFlutterBinding.ensureInitialized();

  //recup liste des cameras dispo
  cameras = await availableCameras();

  runApp(const MyApp());

}

//methode de recup de coordonnée gps de la photo avec geolocator
Future<Position> _getCurrentPosition() async {
  bool serviceEnabled;
  LocationPermission permission;

  //verif gps activé
  serviceEnabled = await Geolocator.isLocationServiceEnabled();
  if(!serviceEnabled){
    print('Gps desactivé');
  }

  //verif permission
  permission = await Geolocator.checkPermission();
  if(permission == LocationPermission.denied){
    permission = await Geolocator.requestPermission();
    if(permission == LocationPermission.denied){
      print('permission de localisation refused');
    }

  }

  if(permission == LocationPermission.deniedForever){
    print('permission refusée définitivement');
  }

  return await Geolocator.getCurrentPosition(
    desiredAccuracy: LocationAccuracy.best,
  );
}

class MyApp extends StatelessWidget{
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {

    return MaterialApp(
      title: 'Kamera_meha',

      home: CameraScreen(camera: cameras.first)
    );
  }
}

class CameraScreen extends StatefulWidget {

  //cameras a utiliser
  final CameraDescription camera;

  const CameraScreen({super.key, required this.camera});


  @override
  State<CameraScreen> createState() => _CameraScreenState();

}

class _CameraScreenState extends State<CameraScreen> {

  late CameraController _controller; //controle de la camera
  late Future<void> _initializeControllerFuture;// pour savoir quand l'initialisation est terminé
  late PhotoService _photoService;
  bool _isRecording = false; // Indique si sa enregistre avec gros bouton en rouge


  @override
  void initState() {
    super.initState();

    //Creation du controller de la camera + resolution
    _controller = CameraController(
    cameras[0], //camera choisit
    ResolutionPreset.high,// resolution
      imageFormatGroup: ImageFormatGroup.jpeg,
    );

    //init de la camera
    _initializeControllerFuture = _controller.initialize();
    _photoService = PhotoService(_controller);

  }

  Future<Position> _getCurrentPosition() async {
    return await Geolocator.getCurrentPosition();
  }

  @override
  void dispose(){
    //liberer les ressources pour eviter les fuites
    _controller.dispose();
    super.dispose();
  }



  //prendre video
  Future<void> _startVideo() async {
    if(!_controller.value.isInitialized) return; //verif camera
    if(_controller.value.isRecordingVideo) return; // ne rien faire si enregistrement deja en cour




    try {
      await _controller.startVideoRecording(); // lancement enregistrement
      setState(() {
        _isRecording = true;  // changement d'état pour le bouton
      });

    }catch (e) {
      print('L enregistrement ne veut pas se lancer : $e');
    }
  }

  // arret de l'enregistrement
  Future<void> _stopVideo() async {



    try{

      final XFile file = await _controller.stopVideoRecording(); // arret record  de la video



      setState(() {
        _isRecording = false;  // changement d'état pour arret du bouton
      });

      print('Video enregistré : ${file.path}'); // chemin ou est enregistré du fichier vidéo
      await saveVideoToDCIM(file.path);
    }catch (e) {
      print('La caméra ne veut pas s éteindre: $e');
    }
  }


  
  
  // sauvegarde video 
  
  Future<void> saveVideoToDCIM(String videoPath) async {
    //chemin actuelle du fichier video
    final File sourceFile = File(videoPath);
    
    // dossier dcim standart de l'android
    final Directory dcimDossier = Directory('/storage/emulated/0/DCIM/Camera');


    //verif si le dossier existe ou le crée
    if(!await dcimDossier.exists()) {
      await dcimDossier.create(recursive: true);
    }

    //creer un nouveau nom de fichier
    final String newFileName = 'video_${DateTime.now().millisecondsSinceEpoch}.jpg';
    final String newChemin = path.join(dcimDossier.path, newFileName);

    //copie la video
    final newFile = await File(videoPath).copy(newChemin);

    await MediaScanner.loadMedia(path: newFile.path);



    print('✅ Vidéo enregistrée dans : ${newFile.path}');
  }






  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("kamera_meha")),
      body: FutureBuilder<void>(
          future: _initializeControllerFuture,
          builder: (context, snapshot){
        // si init terminé, affichage du flux de la camera
            if(snapshot.connectionState == ConnectionState.done){

              return Stack(
                children: [
                  // camerapreview: widget utilisé pour affiché en directe ce que voit la camera
                   CameraPreview(_controller),
                  //Bouton arret/commence enregistrement
                  Positioned(
                    bottom: 20,
                    left: 0,
                    right: 0,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        //bouton photo
                        FloatingActionButton(
                          heroTag: 'photo',
                          onPressed: () {
                            _photoService.takePhoto(
                              initializeControllerFuture: _initializeControllerFuture,
                              getCurrentPosition: _getCurrentPosition,
                              savePhotoToDCIM: _photoService.savePhotoToDCIM,
                            );
                          },
                          child: const Icon(Icons.camera_alt),
                        ),
                        
                        //Bouton video
                        FloatingActionButton(
                          backgroundColor: _isRecording ? Colors.red : Colors.green,
                          child: Icon(_isRecording ? Icons.stop : Icons.videocam),
                          onPressed: _isRecording ? _stopVideo: _startVideo,
                        )
                      ]
                    )
                  )
                ]
              );

            }else {
              // affiche indic de chargement
              return const Center(
                child: CircularProgressIndicator()
              );
            }
      }
      ),
    );
  }
}