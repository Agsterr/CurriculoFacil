/// Nome do arquivo do PDF: `curriculo-joao-silva.pdf` (ou `curriculo.pdf` sem nome).
String pdfFileName(String fullName) {
  const accented = 'áàâãäéèêëíìîïóòôõöúùûüçñ';
  const plain = 'aaaaaeeeeiiiiooooouuuucn';
  var name = fullName.toLowerCase();
  for (var i = 0; i < accented.length; i++) {
    name = name.replaceAll(accented[i], plain[i]);
  }
  final slug = name
      .split(RegExp(r'[^a-z0-9]+'))
      .where((part) => part.isNotEmpty)
      .join('-');
  return slug.isEmpty ? 'curriculo.pdf' : 'curriculo-$slug.pdf';
}
