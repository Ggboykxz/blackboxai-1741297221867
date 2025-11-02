import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../auth/bloc/auth_bloc.dart';
import '../../auth/bloc/auth_state.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';

class VendeurDashboardScreen extends StatelessWidget {
  const VendeurDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tableau de bord'),
      ),
      body: BlocBuilder<AuthBloc, AuthState>(
        builder: (context, state) {
          if (state is! AuthAuthenticated) {
            return const Center(child: CircularProgressIndicator());
          }

          final vendeurId = state.user.id;

          return RefreshIndicator(
            onRefresh: () async {
              // Refresh logic
            },
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  'Bienvenue, ${state.user.name}!',
                  style: Theme.of(context).textTheme.displaySmall,
                ),
                const SizedBox(height: 8),
                Text(
                  'Voici un aperçu de votre activité',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: AppTheme.textSecondary,
                      ),
                ),
                const SizedBox(height: 24),
                StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection(AppConstants.productsCollection)
                      .where('vendeurId', isEqualTo: vendeurId)
                      .snapshots(),
                  builder: (context, snapshot) {
                    final productCount = snapshot.hasData ? snapshot.data!.docs.length : 0;

                    return StreamBuilder<QuerySnapshot>(
                      stream: FirebaseFirestore.instance
                          .collection(AppConstants.ordersCollection)
                          .where('vendeurId', isEqualTo: vendeurId)
                          .snapshots(),
                      builder: (context, orderSnapshot) {
                        final orderCount = orderSnapshot.hasData ? orderSnapshot.data!.docs.length : 0;
                        
                        double totalRevenue = 0;
                        int pendingOrders = 0;

                        if (orderSnapshot.hasData) {
                          for (var doc in orderSnapshot.data!.docs) {
                            final data = doc.data() as Map<String, dynamic>;
                            totalRevenue += (data['totalAmount'] ?? 0).toDouble();
                            if (data['status'] == AppConstants.orderPending) {
                              pendingOrders++;
                            }
                          }
                        }

                        return Column(
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: _buildStatCard(
                                    context,
                                    icon: Icons.inventory,
                                    title: 'Produits',
                                    value: '$productCount',
                                    color: AppTheme.primaryGreen,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _buildStatCard(
                                    context,
                                    icon: Icons.shopping_bag,
                                    title: 'Commandes',
                                    value: '$orderCount',
                                    color: AppTheme.primaryBlue,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: _buildStatCard(
                                    context,
                                    icon: Icons.pending_actions,
                                    title: 'En attente',
                                    value: '$pendingOrders',
                                    color: Colors.orange,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _buildStatCard(
                                    context,
                                    icon: Icons.attach_money,
                                    title: 'Revenus',
                                    value: '${NumberFormat('#,###', 'fr_FR').format(totalRevenue)} FCFA',
                                    color: AppTheme.successColor,
                                    isLarge: true,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        );
                      },
                    );
                  },
                ),
                const SizedBox(height: 24),
                Text(
                  'Commandes récentes',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection(AppConstants.ordersCollection)
                      .where('vendeurId', isEqualTo: vendeurId)
                      .orderBy('createdAt', descending: true)
                      .limit(5)
                      .snapshots(),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    if (snapshot.data!.docs.isEmpty) {
                      return Card(
                        child: Padding(
                          padding: const EdgeInsets.all(32),
                          child: Center(
                            child: Column(
                              children: [
                                Icon(
                                  Icons.shopping_bag_outlined,
                                  size: 60,
                                  color: Colors.grey.shade300,
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  'Aucune commande',
                                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                        color: AppTheme.textSecondary,
                                      ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }

                    return Column(
                      children: snapshot.data!.docs.map((doc) {
                        final data = doc.data() as Map<String, dynamic>;
                        return Card(
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: _getStatusColor(data['status']),
                              child: const Icon(Icons.shopping_bag, color: Colors.white),
                            ),
                            title: Text(data['clientName'] ?? 'Client'),
                            subtitle: Text(
                              '${NumberFormat('#,###', 'fr_FR').format(data['totalAmount'])} FCFA',
                            ),
                            trailing: Chip(
                              label: Text(_getStatusText(data['status'])),
                              backgroundColor: _getStatusColor(data['status']).withOpacity(0.2),
                              labelStyle: TextStyle(
                                color: _getStatusColor(data['status']),
                                fontSize: 12,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    );
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String value,
    required Color color,
    bool isLarge = false,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 12),
            Text(
              title,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: color,
                    fontWeight: FontWeight.bold,
                    fontSize: isLarge ? 16 : 20,
                  ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case AppConstants.orderPending:
        return Colors.orange;
      case AppConstants.orderConfirmed:
        return AppTheme.primaryBlue;
      case AppConstants.orderInProgress:
        return AppTheme.primaryGreen;
      case AppConstants.orderDelivered:
        return AppTheme.successColor;
      case AppConstants.orderCancelled:
        return AppTheme.errorColor;
      default:
        return Colors.grey;
    }
  }

  String _getStatusText(String status) {
    switch (status) {
      case AppConstants.orderPending:
        return 'En attente';
      case AppConstants.orderConfirmed:
        return 'Confirmée';
      case AppConstants.orderInProgress:
        return 'En cours';
      case AppConstants.orderDelivered:
        return 'Livrée';
      case AppConstants.orderCancelled:
        return 'Annulée';
      default:
        return status;
    }
  }
}
