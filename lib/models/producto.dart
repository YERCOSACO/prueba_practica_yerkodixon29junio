class Categoria{
  final int id;
  final String name;
  final String image;

Categoria({
  required this.id,
  required this.name,
  required this.image,
});

factory Categoria.fromJson(Map<String, dynamic> json){
  return Categoria(
    id:  json['id'],
    name: json['name'],
    image: json['image'],
  );
}
Map<String, dynamic> tojson(){
  return{
    'name': name,
    'image':image,
  };
}
}
class Producto{
  final int? id;
  final String title;
  final double price;
  final String description;
  final int  categoryId;
  final List<String> images;
  final Categoria? category;
  
  Producto({
    this.id,
    required this.title,
    required this.price,
    required this.description,
    required this.categoryId,
    required this.images,
    this.category,
});
  factory Producto.fromJson(Map<String, dynamic> json){
    List<String> img1 =[];
    if(json['images'] !=null){
      img1 =List<String>.from(json['images'].map((img){
        String url = img.replaceAll('[', '').replaceAll(']', '').replaceAll('"', '');
        return url;
      }));
  }
   return Producto(

      id: json['id'],
      title: json['title'],
      price: json['price'].toDouble(),
      description: json['description'],
      categoryId:  json['category']['id'],
      images: img1,
      category: Categoria.fromJson(json['category']),

   );


  }
Map<String,dynamic> toJson (){
    return{
      'title':title,
      'price':price,
      'decription':description,
      'categoryId':categoryId,
      'images' images.isEmpty ? ['https://placehold.co/600x400'] : images,
    };
}
String get imagenPrincipal {
    if(images.isNotEmpty && images.first.startsWith('http')){
      return images.first;
    }
    return '//placehold.co/600x400';
}
}