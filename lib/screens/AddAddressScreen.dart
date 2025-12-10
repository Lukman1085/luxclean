import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:nb_utils/nb_utils.dart';
import 'package:laundry_service_app/utils/LSColors.dart';

class AddAddressScreen extends StatefulWidget {
  final String? docId; // Jika null = Tambah Baru, Jika ada = Edit
  final Map<String, dynamic>? initialData;

  AddAddressScreen({this.docId, this.initialData});

  @override
  _AddAddressScreenState createState() => _AddAddressScreenState();
}

class _AddAddressScreenState extends State<AddAddressScreen> {
  User? currentUser = FirebaseAuth.instance.currentUser;
  
  TextEditingController labelCont = TextEditingController();
  TextEditingController addressCont = TextEditingController();
  bool isPrimary = false;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    init();
  }

  init() {
    // Jika Mode Edit, isi data awal
    if (widget.initialData != null) {
      labelCont.text = widget.initialData!['label'];
      addressCont.text = widget.initialData!['fullAddress'];
      isPrimary = widget.initialData!['isPrimary'] ?? false;
    }
  }

  Future<void> _saveAddress() async {
    if (labelCont.text.isEmpty || addressCont.text.isEmpty) {
      toast("Mohon lengkapi data");
      return;
    }

    setState(() => isLoading = true);

    try {
      CollectionReference addrRef = FirebaseFirestore.instance
          .collection('users')
          .doc(currentUser!.uid)
          .collection('addresses');

      // Jika user menandai ini sebagai utama, reset yang lain dulu
      if (isPrimary) {
        var allDocs = await addrRef.get();
        for (var doc in allDocs.docs) {
          await doc.reference.update({'isPrimary': false});
        }
      }

      Map<String, dynamic> data = {
        'label': labelCont.text,
        'fullAddress': addressCont.text,
        'isPrimary': isPrimary,
        'updatedAt': FieldValue.serverTimestamp(),
      };

      if (widget.docId == null) {
        // --- MODE TAMBAH ---
        // Jika ini alamat pertama, otomatis jadi primary
        var checkSnapshot = await addrRef.get();
        if (checkSnapshot.docs.isEmpty) data['isPrimary'] = true;
        
        await addrRef.add(data);
        toast("Alamat berhasil ditambahkan");
      } else {
        // --- MODE EDIT ---
        await addrRef.doc(widget.docId).update(data);
        toast("Alamat berhasil diubah");
      }

      finish(context); // Kembali ke list
    } catch (e) {
      toast("Error: $e");
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(widget.docId == null ? "Tambah Alamat" : "Ubah Alamat",
            style: boldTextStyle(color: LSColorPrimary, size: 18)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: LSColorPrimary),
          onPressed: () => finish(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Label Alamat", style: boldTextStyle()),
            8.height,
            AppTextField(
              controller: labelCont,
              textFieldType: TextFieldType.NAME,
              decoration: InputDecoration(
                hintText: "Contoh: Rumah, Kantor, Kos",
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
            16.height,
            Text("Alamat Lengkap", style: boldTextStyle()),
            8.height,
            AppTextField(
              controller: addressCont,
              textFieldType: TextFieldType.MULTILINE,
              maxLines: 4,
              decoration: InputDecoration(
                hintText: "Jalan, Nomor, Kelurahan, Kecamatan...",
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
            16.height,
            
            // Switch Jadikan Utama
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("Jadikan Alamat Utama", style: primaryTextStyle()),
                Switch(
                  value: isPrimary,
                  activeColor: LSColorPrimary,
                  onChanged: (val) {
                    setState(() => isPrimary = val);
                  },
                )
              ],
            ),

            30.height,
            AppButton(
              text: isLoading ? "Menyimpan..." : "Simpan Alamat",
              color: LSColorPrimary,
              textColor: white,
              width: context.width(),
              shapeBorder: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
              onTap: isLoading ? null : _saveAddress,
            ),
          ],
        ),
      ),
    );
  }
}