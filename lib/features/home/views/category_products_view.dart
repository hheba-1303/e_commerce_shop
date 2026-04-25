import 'package:e_commerce_shop/core/utils/app_assets.dart';
import 'package:e_commerce_shop/core/utils/app_colors.dart';
import 'package:e_commerce_shop/core/utils/app_text_styles.dart';
import 'package:e_commerce_shop/features/home/get_product/data/repo/get_product_repo.dart';
import 'package:e_commerce_shop/features/home/get_product/manager/get_product_cubit/get_product_cubit.dart';
import 'package:e_commerce_shop/features/home/get_product/manager/get_product_cubit/get_product_state.dart';
import 'package:e_commerce_shop/features/shoping_cart/views/product-details.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';

class CategoryProductsView extends StatelessWidget {
  final String categoryName;

  const CategoryProductsView({super.key, required this.categoryName});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => GetProductsCubit(GetProductsRepo())..getProducts(),
      child: Scaffold(
        appBar: AppBar(
          leading: InkWell(
            onTap: () => Navigator.pop(context),
            child: SvgPicture.asset(
              AppAssets.arrowback,
              height: 11,
              width: 11,
              fit: BoxFit.scaleDown,
            ),
          ),
          centerTitle: true,
          title: Text(
            categoryName,
            style: AppTextStyle.appbarstylr,
          ),
        ),
        body: BlocBuilder<GetProductsCubit, GetProductsState>(
          builder: (context, state) {
            if (state is GetProductsLoading) {
              return const Center(
                child: CircularProgressIndicator(color: AppColors.loginbtn),
              );
            } else if (state is GetProductsError) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline, color: Colors.red, size: 48),
                    const SizedBox(height: 16),
                    Text(
                      'Failed to load $categoryName products',
                      style: const TextStyle(
                        color: Colors.red,
                        fontFamily: 'Montserrat',
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () {
                        context.read<GetProductsCubit>().getProducts();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.loginbtn,
                      ),
                      child: const Text(
                        'Retry',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ],
                ),
              );
            } else if (state is GetProductsSuccess) {
              final allProducts = state.products;
              // Basic local filter based on category name (could be improved if API sends category info)
              final filteredProducts = allProducts.where((p) {
                final nameLower = p.name.toLowerCase();
                final descLower = p.description.toLowerCase();
                final categoryLower = categoryName.toLowerCase();
                // We'll show all products if we can't find specific ones, 
                // just so the page isn't empty, or we can strictly filter.
                return nameLower.contains(categoryLower) || descLower.contains(categoryLower);
              }).toList();

              // For demo purposes, if strictly filtering results in empty, just show all clothing items
              // to make sure the user sees something in the UI.
              final displayProducts = filteredProducts.isNotEmpty ? filteredProducts : allProducts;

              if (displayProducts.isEmpty) {
                return Center(
                  child: Text(
                    'No products found for $categoryName',
                    style: const TextStyle(
                      fontFamily: 'Montserrat',
                      fontSize: 16,
                    ),
                  ),
                );
              }

              return GridView.builder(
                padding: const EdgeInsets.all(16),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 0.55,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                ),
                itemCount: displayProducts.length,
                itemBuilder: (context, index) {
                  return _CategoryProductCard(product: displayProducts[index]);
                },
              );
            }
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}

class _CategoryProductCard extends StatelessWidget {
  final Product product;

  const _CategoryProductCard({required this.product});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Get.to(
          () => ProductDetails(
            name: product.name,
            image: product.image,
            price: product.price,
            disc: product.description,
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: const [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 6,
              spreadRadius: 2,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(12),
                    topRight: Radius.circular(12),
                  ),
                ),
                child: ClipRRect(
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(12),
                    topRight: Radius.circular(12),
                  ),
                  child: product.image.startsWith('http')
                      ? Image.network(
                          product.image,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) => const Icon(
                            Icons.broken_image,
                            size: 40,
                            color: Colors.grey,
                          ),
                        )
                      : Image.asset(
                          product.image,
                          fit: BoxFit.cover,
                        ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    product.name,
                    style: const TextStyle(
                      fontFamily: 'Montserrat',
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                      color: Colors.black,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    product.description,
                    style: const TextStyle(
                      fontFamily: 'Montserrat',
                      fontSize: 11,
                      color: Colors.black54,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          '₹${product.price.toStringAsFixed(0)}',
                          style: const TextStyle(
                            fontFamily: 'Montserrat',
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            color: AppColors.loginbtn,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Row(
                        children: [
                          const Icon(
                            Icons.star,
                            color: Colors.amber,
                            size: 14,
                          ),
                          const SizedBox(width: 2),
                          Text(
                            product.rating.toString(),
                            style: const TextStyle(
                              fontFamily: 'Montserrat',
                              fontSize: 12,
                              color: Colors.black54,
                            ),
                          ),
                        ],
                      ),
                    ],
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

