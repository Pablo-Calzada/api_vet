import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../models/pet.dart';
import '../models/nutrition_plan.dart';
import '../models/ingredient.dart';

class PdfService {
  static Future<void> generateAndPrintDiet(
      Pet pet, NutritionPlan plan, List<Map<String, dynamic>> items, {int days = 1}) async {
    
    // 1. Cargamos una fuente moderna (Roboto) para evitar problemas con tildes y eñes
    final fontRegular = await PdfGoogleFonts.robotoRegular();
    final fontBold = await PdfGoogleFonts.robotoBold();

    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(40),
        // 2. Le aplicamos nuestra nueva fuente a todo el documento
        theme: pw.ThemeData.withFont(
          base: fontRegular,
          bold: fontBold,
        ),
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // CABECERA
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                crossAxisAlignment: pw.CrossAxisAlignment.end,
                children: [
                  pw.Text('NUTRICIONE', style: pw.TextStyle(fontSize: 28, fontWeight: pw.FontWeight.bold, color: PdfColors.amber800)),
                  pw.Text('Informe Nutricional', style: const pw.TextStyle(fontSize: 16, color: PdfColors.grey700)),
                ]
              ),
              pw.Divider(thickness: 2, color: PdfColors.amber800),
              pw.SizedBox(height: 20),

              // DATOS DEL PACIENTE
              pw.Text('DATOS DEL PACIENTE', style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 5),
              pw.Text('Nombre: ${pet.name} (${pet.species == 'feline' ? 'Gato' : 'Perro'})'),
              pw.Text('Raza: ${pet.breed}'),
              pw.Text('Peso actual: ${pet.weight} kg'),
              pw.SizedBox(height: 20),

              // DATOS DE LA DIETA
              pw.Text('DETALLES DE LA DIETA', style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 5),
              pw.Text('Receta: ${plan.name}'),
              pw.Text('Fecha de formulación: ${plan.date}'),
              pw.SizedBox(height: 20),

              // LISTA DE LA COMPRA / INGREDIENTES
              pw.Container(
                padding: const pw.EdgeInsets.all(10),
                decoration: const pw.BoxDecoration(
                  color: PdfColors.grey100,
                  borderRadius: pw.BorderRadius.all(pw.Radius.circular(8)),
                ),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text('INGREDIENTES (Para $days día${days > 1 ? 's' : ''})', style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
                    pw.SizedBox(height: 10),
                    ...items.map((item) {
                      final Ingredient ing = item['ingredient'];
                      final double qty = item['quantity'];
                      return pw.Padding(
                        padding: const pw.EdgeInsets.only(bottom: 4),
                        child: pw.Row(
                          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                          children: [
                            pw.Text('- ${ing.name}'),
                            pw.Text('${qty.toStringAsFixed(1)} g', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                          ]
                        )
                      );
                    }).toList(),
                  ]
                )
              ),

              pw.SizedBox(height: 30),

              // INSTRUCCIONES O NOTAS
              pw.Text('INSTRUCCIONES:', style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 5),
              pw.Text(
                plan.notes.isNotEmpty 
                    ? plan.notes 
                    : 'Sirva los ingredientes según las indicaciones de su nutricionista veterinario. Mantenga siempre agua fresca a disposición del animal.',
                style: const pw.TextStyle(color: PdfColors.grey800),
              ),

              pw.Spacer(),

              // PIE DE PÁGINA
              pw.Divider(color: PdfColors.grey400),
              pw.Center(
                child: pw.Text('Generado con la App de Nutricione - Uso exclusivo profesional', style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey600))
              ),
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name: 'Dieta_${pet.name.replaceAll(' ', '_')}_${plan.date.replaceAll('/', '-')}.pdf',
    );
  }
}