import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:warehouse_app/features/warehouses/domain/entites/warehouse_entity.dart';
import 'package:warehouse_app/features/warehouses/presentation/widgets/warehouse_list_item.dart';
import '../bloc/warehouse_bloc.dart';

class WarehouseList extends StatefulWidget {
  final List<Warehouse> warehouses;
  final bool hasReachedMax;
  final bool isLoading;
  final bool isRefreshing;
  final Function() onLoadMore;
  final Function(Warehouse) onItemTap;
  final Function()? onRefresh;
  final ScrollController? externalController;
  final Widget? emptyStateWidget;
  final EdgeInsetsGeometry? padding;
  final bool showMapPreviews;

  const WarehouseList({
    required this.warehouses,
    required this.hasReachedMax,
    required this.onLoadMore,
    required this.onItemTap,
    this.isLoading = false,
    this.isRefreshing = false,
    this.onRefresh,
    this.externalController,
    this.emptyStateWidget,
    this.padding,
    this.showMapPreviews = true,
    Key? key,
  }) : super(key: key);

  @override
  State<WarehouseList> createState() => _WarehouseListState();
}

class _WarehouseListState extends State<WarehouseList> {
  late ScrollController _scrollController;
  bool _isLoadingMore = false;
  DateTime? _lastLoadMoreTime;

  @override
  void initState() {
    super.initState();
    _scrollController = widget.externalController ?? ScrollController();
    _scrollController.addListener(_onScroll);
  }

  @override
  void didUpdateWidget(WarehouseList oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.externalController != oldWidget.externalController) {
      _scrollController.removeListener(_onScroll);
      _scrollController = widget.externalController ?? ScrollController();
      _scrollController.addListener(_onScroll);
    }
  }

  @override
  void dispose() {
    if (widget.externalController == null) {
      _scrollController.dispose();
    } else {
      _scrollController.removeListener(_onScroll);
    }
    super.dispose();
  }

  void _onScroll() {
    final now = DateTime.now();
    if (_lastLoadMoreTime != null &&
        now.difference(_lastLoadMoreTime!) < const Duration(seconds: 1)) {
      return;
    }

    if (_isBottom &&
        !_isLoadingMore &&
        !widget.hasReachedMax &&
        !widget.isLoading &&
        !widget.isRefreshing) {
      setState(() {
        _isLoadingMore = true;
        _lastLoadMoreTime = now;
      });
      widget.onLoadMore();
      SchedulerBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() => _isLoadingMore = false);
      });
    }
  }

  bool get _isBottom {
    if (!_scrollController.hasClients) return false;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.offset;
    return currentScroll >= (maxScroll * 0.9) && currentScroll > 0;
  }

  Future<void> _handleRefresh() async {
    context.read<WarehouseBloc>().add(RefreshWarehouses());
    await Future.delayed(const Duration(milliseconds: 500));
  }
  @override
  Widget build(BuildContext context) {
    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        if (notification is ScrollEndNotification && _isBottom) {
          _onScroll();
        }
        return false;
      },
      child: RefreshIndicator(
        onRefresh: _handleRefresh,
        color: Theme.of(context).primaryColor,
        displacement: 40,
        strokeWidth: 2,
        child: CustomScrollView(
          controller: _scrollController,
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverPadding(
              padding: widget.padding ??
                  const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
              sliver: _buildWarehouseList(),
            ),
            _buildBottomLoader(),
          ],
        ),
      ),
    );
  }

  Widget _buildWarehouseList() {
    if (widget.warehouses.isEmpty) {
      return SliverFillRemaining(
        child: widget.emptyStateWidget ?? Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.warehouse, size: 48, color: Colors.grey),
              const SizedBox(height: 16),
              Text(
                'No warehouses found',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Colors.grey,
                ),
              ),
              if (widget.onRefresh != null) ...[
                const SizedBox(height: 16),
                TextButton.icon(
                  icon: const Icon(Icons.refresh),
                  label: const Text('Refresh'),
                  onPressed: _handleRefresh,
                ),
              ],
            ],
          ),
        ),
      );
    }

    return SliverList(
      delegate: SliverChildBuilderDelegate(
            (context, index) {
          final warehouse = widget.warehouses[index];
          return WarehouseListItem(
            key: ValueKey('${warehouse.id}_$index'),
            warehouse: warehouse,
            onTap: () => widget.onItemTap(warehouse),
            //showMapPreview: widget.showMapPreviews,
          );
        },
        childCount: widget.warehouses.length,
        addAutomaticKeepAlives: true,
        addRepaintBoundaries: true,
      ),
    );
  }

  Widget _buildBottomLoader() {
    if (widget.isRefreshing && widget.warehouses.isEmpty) {
      return const SliverFillRemaining(
        child: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (_isLoadingMore || widget.isLoading) {
      return SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Center(
            child: SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Theme.of(context).primaryColor,
              ),
            ),
          ),
        ),
      );
    }

    if (widget.hasReachedMax && widget.warehouses.isNotEmpty) {
      return SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Center(
            child: Text(
              'You\'ve reached the end',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Colors.grey,
              ),
            ),
          ),
        ),
      );
    }

    return const SliverToBoxAdapter(child: SizedBox.shrink());
  }
}