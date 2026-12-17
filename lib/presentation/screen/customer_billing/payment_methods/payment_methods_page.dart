import 'package:ez_localization/ez_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:flutter_skeleton/presentation/screen/customer_billing/payment_methods/bloc/payment_methods_bloc.dart';
import '../../../../util/app_colors.dart';
import '../../../../util/uuid_util.dart';
import 'bloc/payment_methods_event.dart';
import 'bloc/payment_methods_state.dart';
import 'widgets/payment_methods_header.dart';
import 'widgets/payment_method_selection_list.dart';
import 'widgets/payment_method_management_view.dart';

class PaymentMethodsPage extends StatefulWidget {
  final Future<String?> Function()? tokenizeCard;
  final bool selectionMode;
  final String? initialSelectedPaymentMethodId;
  final ValueChanged<String>? onPaymentMethodSelected;

  const PaymentMethodsPage({
    super.key,
    this.tokenizeCard,
    this.selectionMode = false,
    this.initialSelectedPaymentMethodId,
    this.onPaymentMethodSelected,
  });

  @override
  State<PaymentMethodsPage> createState() => _PaymentMethodsPageState();
}

class _PaymentMethodsPageState extends State<PaymentMethodsPage> {
  String? selectedPaymentMethodId;

  @override
  void initState() {
    super.initState();
    selectedPaymentMethodId = widget.initialSelectedPaymentMethodId;
    context.read<PaymentMethodBloc>().add(const FetchPaymentMethodsEvent());
  }

  Future<void> _addCard(PaymentMethodLoadedState state) async {
    if (state.offlinePaymentsOnly) return;
    if (widget.tokenizeCard == null) {
      _showMessage('Card gateway is not configured.');
      return;
    }

    try {
      final token = await widget.tokenizeCard!();
      if (!mounted || token == null || token.isEmpty) return;

      context.read<PaymentMethodBloc>().add(
        AddPaymentMethodEvent(
          paymentMethodToken: token,
          isDefault: state.paymentMethods.isEmpty,
          idempotencyKey: UuidUtil.generateV4(),
        ),
      );
    } catch (e) {
      if (mounted) _showMessage('Unable to tokenize card. Please try again.');
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  void _confirmSelection(PaymentMethodLoadedState state) {
    final methodId = selectedPaymentMethodId;
    final exists = state.paymentMethods.any((method) => method.id == methodId);

    if (methodId == null || !exists) {
      _showMessage('Please select a valid payment method.');
      return;
    }

    widget.onPaymentMethodSelected?.call(methodId);
    Navigator.pop(context, methodId);
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<PaymentMethodBloc, PaymentMethodState>(
      listener: (context, state) {
        if (state is PaymentMethodLoadedState && state.message != null) {
          _showMessage(state.message!);
        }
        if (state is PaymentMethodErrorState) {
          _showMessage(state.message);
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.dashboardBg,
        body: SafeArea(
          child: Column(
            children: [
              const PaymentMethodsHeader(),
              8.verticalSpace,
              Expanded(
                child: BlocBuilder<PaymentMethodBloc, PaymentMethodState>(
                  builder: (context, state) {
                    if (state is PaymentMethodLoadingState) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    if (state is PaymentMethodErrorState) {
                      return Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(state.message),
                            12.verticalSpace,
                            ElevatedButton(
                              onPressed: () => context.read<PaymentMethodBloc>().add(const FetchPaymentMethodsEvent()),
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      );
                    }

                    if (state is! PaymentMethodLoadedState) {
                      return const SizedBox.shrink();
                    }

                    return Stack(
                      children: [
                        widget.selectionMode
                            ? PaymentMethodSelectionList(
                          paymentMethods: state.paymentMethods,
                          selectedId: selectedPaymentMethodId,
                          onSelected: (id) => setState(() => selectedPaymentMethodId = id),
                          onConfirm: () => _confirmSelection(state),
                        )
                            : PaymentMethodManagementView(
                          state: state,
                          onAddCard: () => _addCard(state),
                          onMakeDefault: (method) {
                            if (method.id == null) return;
                            context.read<PaymentMethodBloc>().add(
                              UpdatePaymentMethodEvent(
                                paymentMethodId: method.id!,
                                isDefault: true,
                                idempotencyKey: UuidUtil.generateV4(),
                              ),
                            );
                          },
                          onRemove: (method) {
                            if (method.id == null) return;
                            context.read<PaymentMethodBloc>().add(
                              RemovePaymentMethodEvent(
                                paymentMethodId: method.id!,
                                idempotencyKey: UuidUtil.generateV4(),
                              ),
                            );
                          },
                          onAutoPayChanged: (value) {
                            final defaultMethod = state.paymentMethods
                                .where((method) => method.isDefault)
                                .firstOrNull;

                            if (defaultMethod?.id == null) {
                              _showMessage('Add a default card first.');
                              return;
                            }

                            context.read<PaymentMethodBloc>().add(
                              UpdatePaymentMethodEvent(
                                paymentMethodId: defaultMethod!.id!,
                                isDefault: true,
                                autoPayEnabled: value,
                                idempotencyKey: UuidUtil.generateV4(),
                              ),
                            );
                          },
                        ),
                        if (state.isUpdating)
                          Positioned.fill(
                            child: Container(
                              color: AppColors.black.withOpacity(0.04),
                              child: const Center(child: CircularProgressIndicator()),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}