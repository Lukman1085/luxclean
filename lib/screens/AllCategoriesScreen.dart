import 'package:flutter/material.dart';
import 'package:nb_utils/nb_utils.dart';
import 'package:laundry_service_app/model/ListBahan.dart'; // Import Data
import 'package:laundry_service_app/components/CategoryItemComponent.dart'; // Import Component

class AllCategoriesScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Semua Kategori", style: boldTextStyle()),
        backgroundColor: context.cardColor,
        centerTitle: true,
        elevation: 0,
        iconTheme: IconThemeData(color: black),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Wrap(
          alignment: WrapAlignment.start,
          runSpacing: 16,
          spacing: 16,
          // Tampilkan SEMUA data di sini
          children: dataLaundry.map((kategori) {
            return CategoryItemComponent(category: kategori);
          }).toList(),
        ),
      ),
    );
  }
}
