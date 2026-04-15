import 'package:flutter/material.dart';
import '../services/image_service.dart';

class ImageScreen extends StatefulWidget {
  const ImageScreen({super.key});

  @override
  State<ImageScreen> createState() => _ImageScreenState();
}

class _ImageScreenState extends State<ImageScreen> {
  final TextEditingController widthController =
  TextEditingController(text: "300");
  final TextEditingController heightController =
  TextEditingController(text: "200");
  final TextEditingController textController = TextEditingController();

  String imageUrl = "";

  String selectedFormat = "png";
  String selectedFont = "poppins";

  final List<String> formats = ["png", "jpeg", "webp"];
  final List<String> fonts = [
    "bitter",
    "cairo",
    "comfortaa",
    "cookie",
    "dosis",
    "lobster",
    "pacifico",
    "poppins",
    "quicksand",
    "ubuntu"
  ];

  /// GENERATE IMAGE
  void generateImage() {
    int width = int.tryParse(widthController.text) ?? 300;
    int height = int.tryParse(heightController.text) ?? 200;

    String url = ImageService.generateImage(
      width: width,
      height: height,
      text: textController.text,
      bgColor: "008080",
      textColor: "ffffff",
      format: selectedFormat,
      fontFamily: selectedFont,
      fontSize: 20,
    );

    setState(() {
      imageUrl = url;
    });
  }

  /// IDENTICON
  void generateIcon() {
    setState(() {
      imageUrl = ImageService.generateIdenticon("abc123", 150);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Images"),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [

            /// WIDTH
            TextField(
              controller: widthController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Width",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 10),

            /// HEIGHT
            TextField(
              controller: heightController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Height",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 10),

            /// TEXT
            TextField(
              controller: textController,
              decoration: const InputDecoration(
                labelText: "Text on Image",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 10),

            /// FORMAT DROPDOWN
            DropdownButtonFormField(
              value: selectedFormat,
              items: formats
                  .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                  .toList(),
              onChanged: (value) {
                setState(() {
                  selectedFormat = value.toString();
                });
              },
              decoration: const InputDecoration(
                labelText: "Format",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 10),

            /// FONT DROPDOWN
            DropdownButtonFormField(
              value: selectedFont,
              items: fonts
                  .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                  .toList(),
              onChanged: (value) {
                setState(() {
                  selectedFont = value.toString();
                });
              },
              decoration: const InputDecoration(
                labelText: "Font",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 20),

            /// BUTTONS
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: generateImage,
                    child: const Text("Generate Image"),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    onPressed: generateIcon,
                    child: const Text("Identicon"),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            /// RESULT IMAGE
            if (imageUrl.isNotEmpty)
              Column(
                children: [
                  const Text(
                    "Generated Image",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  Image.network(imageUrl),
                ],
              ),
          ],
        ),
      ),
    );
  }
}