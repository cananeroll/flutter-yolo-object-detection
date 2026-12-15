import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_vision/flutter_vision.dart';
import 'package:image_picker/image_picker.dart';

void main() {
  runApp(const MaterialApp(
    debugShowCheckedModeBanner: false,
    home: YoloTespitEkrani(),
  ));
}

class YoloTespitEkrani extends StatefulWidget {
  const YoloTespitEkrani({super.key});

  @override
  State<YoloTespitEkrani> createState() => _YoloTespitEkraniState();
}

class _YoloTespitEkraniState extends State<YoloTespitEkrani> {
  YoloModel? model;
  File? secilenResim;
  List<Detection> tespitler = [];
  Size resimBoyutu = const Size(1, 1);
  bool yukleniyor = true;
  String? hataMesaji;

  @override
  void initState() {
    super.initState();
    modeliYukle();
  }

  Future<void> modeliYukle() async {
    try {
      final yuklenen = await YoloModel.load(
        modelPath: 'assets/best.tflite',
        labelsPath: 'assets/labels.txt',
      );
      setState(() {
        model = yuklenen;
        yukleniyor = false;
      });
    } catch (e) {
      setState(() {
        hataMesaji = "Model yüklenemedi: $e";
        yukleniyor = false;
      });
    }
  }

  Future<void> resimSecVeTespitEt(ImageSource kaynak) async {
    if (model == null) return;
    final ImagePicker picker = ImagePicker();
    final XFile? dosya = await picker.pickImage(source: kaynak);
    if (dosya == null) return;

    final File resimDosyasi = File(dosya.path);
    final Uint8List bytes = await resimDosyasi.readAsBytes();

    final YoloResult sonuc = await model!.detectImage(
      bytes,
      options: const DetectionOptions(
        confidenceThreshold: 0.65,
        iouThreshold: 0.45,
      ),
    );

    setState(() {
      secilenResim = resimDosyasi;
      resimBoyutu = sonuc.imageSize;
      tespitler = sonuc.detections;
    });
  }

  @override
  void dispose() {
    model?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    int kisiSayisi = tespitler.where((d) => d.label.toLowerCase() == 'person').length;
    int aracSayisi = tespitler.where((d) => d.label.toLowerCase() == 'vehicle').length;

    return Scaffold(
      appBar: AppBar(
        title: const Text("YOLO Nesne Tespiti"),
        backgroundColor: Colors.blueGrey[900],
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Expanded(
            child: Center(
              child: yukleniyor
                  ? const CircularProgressIndicator()
                  : hataMesaji != null
                      ? Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Text(hataMesaji!, style: const TextStyle(color: Colors.red)),
                        )
                      : secilenResim == null
                          ? const Text("Test etmek için aşağıdan resim seçin")
                          : LayoutBuilder(
                              builder: (context, constraints) {
                                double oranX = constraints.maxWidth / resimBoyutu.width;
                                double oranY = constraints.maxHeight / resimBoyutu.height;
                                double olcek = oranX < oranY ? oranX : oranY;

                                double gosterilenGenislik = resimBoyutu.width * olcek;
                                double gosterilenYukseklik = resimBoyutu.height * olcek;

                                return SizedBox(
                                  width: gosterilenGenislik,
                                  height: gosterilenYukseklik,
                                  child: Stack(
                                    children: [
                                      Image.file(
                                        secilenResim!,
                                        width: gosterilenGenislik,
                                        height: gosterilenYukseklik,
                                        fit: BoxFit.contain,
                                      ),
                                      ...tespitler.map((d) {
                                        double left = d.box.left * olcek;
                                        double top = d.box.top * olcek;
                                        double width = d.box.width * olcek;
                                        double height = d.box.height * olcek;
                                        double guven = d.confidence * 100;
                                        bool kisiMi = d.label.toLowerCase() == 'person';
                                        Color kutuRengi = kisiMi ? Colors.green : Colors.blue;

                                        return Positioned(
                                          left: left,
                                          top: top,
                                          width: width,
                                          height: height,
                                          child: Container(
                                            decoration: BoxDecoration(
                                              border: Border.all(color: kutuRengi, width: 2),
                                            ),
                                            child: Align(
                                              alignment: Alignment.topLeft,
                                              child: Container(
                                                color: kutuRengi,
                                                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                                                child: Text(
                                                  "${d.label} %${guven.toStringAsFixed(0)}",
                                                  style: const TextStyle(color: Colors.white, fontSize: 12),
                                                ),
                                              ),
                                            ),
                                          ),
                                        );
                                      }),
                                    ],
                                  ),
                                );
                              },
                            ),
            ),
          ),
          if (secilenResim != null)
            Container(
              width: double.infinity,
              color: Colors.blueGrey[50],
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.person, color: Colors.green),
                      const SizedBox(width: 6),
                      Text(
                        "Kişi: $kisiSayisi",
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      const Icon(Icons.directions_car, color: Colors.blue),
                      const SizedBox(width: 6),
                      Text(
                        "Araç: $aracSayisi",
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton.icon(
                  onPressed: model != null ? () => resimSecVeTespitEt(ImageSource.gallery) : null,
                  icon: const Icon(Icons.photo_library),
                  label: const Text("Galeriden Seç"),
                ),
                ElevatedButton.icon(
                  onPressed: model != null ? () => resimSecVeTespitEt(ImageSource.camera) : null,
                  icon: const Icon(Icons.camera_alt),
                  label: const Text("Kamera"),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
