import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:logging/logging.dart'; // Importa el paquete logging
import '../services/medicine_service.dart';
import '../widgets/medicine_card.dart';
import 'add_medicine_screen.dart';
import 'settings_screen.dart'; // Importa la pantalla de configuración

class HomeScreen extends StatefulWidget {
  final Function(bool) toggleTheme;
  final bool isDarkMode;

  const HomeScreen({super.key, required this.toggleTheme, required this.isDarkMode});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  BannerAd? _bannerAd;
  bool _isBannerAdLoaded = false;
  InterstitialAd? _interstitialAd;
  final Logger _logger = Logger('HomeScreen'); // Crea una instancia de Logger

  @override
  void initState() {
    super.initState();
    _loadBannerAd();
    _loadInterstitialAd();
  }

  // Cargar el banner
  void _loadBannerAd() {
    _bannerAd = BannerAd(
      adUnitId: 'ca-app-pub-4888490528261324/4028625364', // ID de tu bloque de anuncio
      size: AdSize.banner,
      request: AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          setState(() {
            _isBannerAdLoaded = true;
          });
        },
        onAdFailedToLoad: (ad, error) {
          ad.dispose();
          _logger.severe("Error al cargar el banner: ${error.message}");
        },
      ),
    );
    _bannerAd!.load();
  }

  // Cargar el interstitial
  void _loadInterstitialAd() {
    InterstitialAd.load(
      adUnitId: 'ca-app-pub-4888490528261324/1106948554', // ID de tu bloque de anuncio interstitial
      request: AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _interstitialAd = ad;
        },
        onAdFailedToLoad: (error) {
          _logger.severe("Error al cargar el interstitial: ${error.message}");
        },
      ),
    );
  }

  // Mostrar el interstitial cuando sea necesario
  void _showInterstitialAd() {
    if (_interstitialAd != null) {
      _interstitialAd!.show();
    } else {
      _logger.warning("Intersticial no cargado");
    }
  }

  @override
  void dispose() {
    _bannerAd?.dispose(); // Liberar recursos del banner
    _interstitialAd?.dispose(); // Liberar recursos del interstitial
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Image.asset(
              'assets/images/logo.png', // Asegúrate de que el logo esté en la carpeta assets
              height: 40, // Ajusta el tamaño del logo según sea necesario
            ),
            const SizedBox(width: 10), // Espacio entre el logo y el texto
            const Text(
              'MediAlarm',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.settings),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => SettingsScreen()),
              );
            },
          ),
        ],
      ),
      body: Consumer<MedicineService>(
        builder: (context, medicineService, child) {
          if (medicineService.medicines.isEmpty) {
            return const Center(
              child: Text(
                'No tienes recordatorios aún.\nAgrega uno con el botón +',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
              ),
            );
          }
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: ListView.builder(
              itemCount: medicineService.medicines.length,
              itemBuilder: (context, index) {
                final medicine = medicineService.medicines[index];
                return GestureDetector(
                  onTap: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => AddMedicineScreen(
                          medicine: medicine,
                          index: index,
                        ),
                      ),
                    );
                    setState(() {}); // ✅ Refresca la UI al volver de la pantalla de edición
                  },
                  child: MedicineCard(
                    medicine: medicine,
                    onDelete: () {
                      Provider.of<MedicineService>(context, listen: false).removeMedicine(index);
                      setState(() {}); // ✅ Asegura que la UI se actualice al eliminar un medicamento
                    },
                  ),
                );
              },
            ),
          );
        },
      ),
      floatingActionButton: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          FloatingActionButton.extended(
            heroTag: 'calendarTag', // ✅ Evita conflictos de Hero
            onPressed: () {
              Navigator.pushNamed(context, '/calendar');
            },
            backgroundColor: Colors.orange, // Cambiar el color a naranja
            icon: const Icon(Icons.calendar_today),
            label: const Text("Calendario"),
          ),
          const SizedBox(width: 12), // Espacio entre botones
          FloatingActionButton(
            heroTag: 'addMedicineTag',
            onPressed: () {
              _showInterstitialAd(); // Mostrar el interstitial al agregar un medicamento
              Navigator.pushNamed(context, '/add_medicine');
            },
            backgroundColor: Colors.blueAccent,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: const Icon(Icons.add, size: 28),
          ),
        ],
      ),
      bottomNavigationBar: _isBannerAdLoaded
          ? Container(
              color: Colors.transparent,
              width: _bannerAd!.size.width.toDouble(),
              height: _bannerAd!.size.height.toDouble(),
              child: AdWidget(ad: _bannerAd!),
            )
          : SizedBox.shrink(),
    );
  }
}
