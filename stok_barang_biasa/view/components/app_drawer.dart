import 'package:flutter/material.dart';
import 'package:stok_barang/view/form/barang_masuk.dart';
import 'package:stok_barang/view/riwayat/daftar_dokumen_barang.dart';
import 'package:stok_barang/view/dashboard/grid_barang.dart';
import 'package:stok_barang/theme/app_colors.dart';

class AppDrawer extends StatefulWidget {
  final String selectedMenu;
  const AppDrawer({super.key, this.selectedMenu = ''});

  @override
  State<AppDrawer> createState() => _AppDrawerState();
}

class _AppDrawerState extends State<AppDrawer> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      width: 320,
      backgroundColor: AppColors.backgroundLight,
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.backgroundGradientStart,
              AppColors.backgroundGradientEnd,
            ],
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildDrawerHeader(),

            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Column(
                children: [
                  // DAFTAR BARANG (Utama)
                  _buildMenuItem(
                    id: "grid barang",
                    title: "DAFTAR BARANG",
                    icon: Icons.warehouse,
                    onTap: () {
                      Navigator.pop(context); // Tutup drawer
                      if (widget.selectedMenu != "grid barang") {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const GridBarang(),
                          ),
                        );
                      }
                    },
                  ),

                  // Di dalam AppDrawer - Menu BARANG MASUK
                  _buildMenuItem(
                    id: "masuk",
                    title: "BARANG MASUK",
                    icon: Icons.arrow_forward,
                    onTap: () {
                      Navigator.pop(context); // Tutup drawer
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const BarangMasuk(),
                        ),
                      ).then((result) {
                        if (result == true) {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const GridBarang(),
                            ),
                          );
                        }
                      });
                    },
                  ),

                  // DOKUMEN
                  _buildMenuItem(
                    id: "dokumen",
                    title: "DOKUMEN",
                    icon: Icons.history_edu_sharp,
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const DokumenStokPage(),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),

            const Spacer(),

            Padding(
              padding: const EdgeInsets.only(bottom: 20),
              child: Center(
                child: Text(
                  "Versi 1.0.0",
                  style: TextStyle(
                    color: AppColors.textBrown,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawerHeader() {
    return Container(
      height: 150,
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.drawerHeaderEnd,
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.drawerHeaderStart, AppColors.drawerHeaderEnd],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            offset: const Offset(0, 3),
            blurRadius: 5,
          ),
        ],
        border: Border(
          bottom: BorderSide(
            color: AppColors.textWhite.withOpacity(0.5),
            width: 1,
          ),
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Container(
              height: 60,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.textWhite.withOpacity(0.3),
                    AppColors.textWhite.withOpacity(0.0),
                  ],
                ),
              ),
            ),
          ),

          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.textWhite,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.inventory_2,
                    size: 40,
                    color: Colors.orange.shade800,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  "STOK BARANG",
                  style: TextStyle(
                    color: AppColors.textWhite,
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    shadows: [
                      Shadow(
                        color: Colors.black26,
                        offset: Offset(1, 1),
                        blurRadius: 2,
                      ),
                    ],
                    letterSpacing: 1.0,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem({
    required String id,
    required String title,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    bool isActive = widget.selectedMenu == id;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 6,
        ), // Changed 12/4 to 16/6
        height: 55, // 50 -> 55 for slightly easier touch
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10), // 8 -> 10 rounded
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: isActive
                ? [AppColors.secondaryAccent, AppColors.backgroundGradientEnd]
                : [Colors.amber.shade400, AppColors.primary],
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.shadow,
              offset: const Offset(2, 2),
              blurRadius: 4,
            ),
          ],
          border: Border.all(color: AppColors.border, width: 1.5),
        ),
        child: Stack(
          children: [
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Container(
                height: 25,
                decoration: BoxDecoration(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(10),
                  ),
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      AppColors.textWhite.withOpacity(0.35),
                      AppColors.textWhite.withOpacity(0.0),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
              child: Row(
                children: [
                  Icon(icon, color: AppColors.textWhite, size: 22),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      title,
                      style: TextStyle(
                        color: AppColors.textWhite,
                        fontSize: 14, // 13 -> 14
                        fontWeight: isActive
                            ? FontWeight.bold
                            : FontWeight.w800,
                        shadows: const [
                          Shadow(
                            color: Colors.black45,
                            offset: Offset(1, 1),
                            blurRadius: 2,
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (isActive)
                    const Icon(
                      Icons.check_circle,
                      color: Colors.white70,
                      size: 16,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
