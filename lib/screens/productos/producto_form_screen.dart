import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/producto.dart';
import '../../providers/producto_provider.dart';

class ProductoFormScreen extends StatefulWidget {
  final Producto? producto;

  const ProductoFormScreen({super.key, this.producto});

  @override
  State<ProductoFormScreen> createState() => _ProductoFormScreenState();
}

class _ProductoFormScreenState extends State<ProductoFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _priceController;
  late TextEditingController _descController;
  late TextEditingController _imageController;
  late TextEditingController _categoryIdController;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.producto?.title ?? '');
    _priceController = TextEditingController(
        text: widget.producto != null ? widget.producto!.price.toString() : '');
    _descController = TextEditingController(text: widget.producto?.description ?? '');
    _imageController = TextEditingController(
        text: widget.producto?.images.isNotEmpty == true
            ? widget.producto!.images.first
            : '');
    _categoryIdController = TextEditingController(
        text: widget.producto != null ? widget.producto!.categoryId.toString() : '');
  }

  void _guardar() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      final producto = Producto(
        id: widget.producto?.id,
        title: _titleController.text.trim(),
        price: double.parse(_priceController.text.trim()),
        description: _descController.text.trim(),
        categoryId: int.parse(_categoryIdController.text.trim()),
        images: [
          _imageController.text.trim().isEmpty
              ? 'https://placehold.co/600x400'
              : _imageController.text.trim()
        ],
      );

      final provider = Provider.of<ProductoProvider>(context, listen: false);
      bool success;

      if (widget.producto == null) {
        success = await provider.createProducto(producto);
      } else {
        success = await provider.updateProducto(producto);
      }

      if (mounted) {
        setState(() => _isLoading = false);
        if (success) {
          Navigator.pop(context);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Error al guardar el producto'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.producto == null ? 'Nuevo Producto' : 'Editar Producto'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                    labelText: 'Nombre del producto', border: OutlineInputBorder()),
                validator: (v) => v!.trim().isEmpty ? 'Campo requerido' : null,
              ),
              const SizedBox(height: 15),
              TextFormField(
                controller: _priceController,
                decoration: const InputDecoration(
                    labelText: 'Precio (\$)', border: OutlineInputBorder()),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                validator: (v) {
                  if (v!.trim().isEmpty) return 'Campo requerido';
                  if (double.tryParse(v) == null) return 'Número inválido';
                  if (double.parse(v) <= 0) return 'Debe ser mayor a 0';
                  return null;
                },
              ),
              const SizedBox(height: 15),
              TextFormField(
                controller: _categoryIdController,
                decoration: const InputDecoration(
                    labelText: 'ID de categoría', border: OutlineInputBorder()),
                keyboardType: TextInputType.number,
                validator: (v) {
                  if (v!.trim().isEmpty) return 'Campo requerido';
                  if (int.tryParse(v) == null) return 'Debe ser un número entero';
                  return null;
                },
              ),
              const SizedBox(height: 15),
              TextFormField(
                controller: _descController,
                decoration: const InputDecoration(
                    labelText: 'Descripción',
                    border: OutlineInputBorder(),
                    alignLabelWithHint: true),
                maxLines: 4,
                validator: (v) => v!.trim().isEmpty ? 'Campo requerido' : null,
              ),
              const SizedBox(height: 15),
              TextFormField(
                controller: _imageController,
                decoration: const InputDecoration(
                    labelText: 'URL de imagen (opcional)',
                    border: OutlineInputBorder()),
                keyboardType: TextInputType.url,
              ),
              const SizedBox(height: 30),
              ElevatedButton(
                onPressed: _isLoading ? null : _guardar,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF007bff),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Text(widget.producto == null ? 'REGISTRAR' : 'ACTUALIZAR'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}