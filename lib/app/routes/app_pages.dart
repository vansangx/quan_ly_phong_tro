import 'package:get/get.dart';
import '../middleware/auth_middleware.dart';
import '../modules/bill_detail/bindings/bill_detail_binding.dart';
import '../modules/bill_detail/views/bill_detail_view.dart';
import '../modules/create_contract/bindings/create_contract_binding.dart';
import '../modules/create_contract/views/create_contract_view.dart';
import '../modules/dashboard/bindings/dashboard_binding.dart';
import '../modules/dashboard/views/dashboard_view.dart';
import '../modules/home/bindings/home_binding.dart';
import '../modules/home/views/home_view.dart';
import '../modules/login/bindings/login_binding.dart';
import '../modules/login/views/login_view.dart';
import '../modules/payment_qr/bindings/payment_qr_binding.dart';
import '../modules/payment_qr/views/payment_qr_view.dart';
import '../modules/register/bindings/register_binding.dart';
import '../modules/register/views/register_view.dart';
import '../modules/repair_request/bindings/repair_request_binding.dart';
import '../modules/repair_request/views/repair_request_view.dart';
import '../modules/room_detail/bindings/room_detail_binding.dart';
import '../modules/room_detail/views/room_detail_view.dart';
import '../modules/tenant_home/bindings/tenant_home_binding.dart';
import '../modules/tenant_home/views/tenant_home_view.dart';

import 'app_routes.dart';

class AppPages {
  AppPages._();

  static const INITIAL = Routes.LOGIN;

  static final routes = [
    GetPage(
      name: Paths.LOGIN,
      page: () => const LoginView(),
      binding: LoginBinding(),
    ),
    GetPage(
      name: Paths.REGISTER,
      page: () => const RegisterView(),
      binding: RegisterBinding(),
    ),
    GetPage(
      name: Paths.HOME,
      page: () => const HomeView(),
      binding: HomeBinding(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: Paths.TENANT_HOME,
      page: () => const TenantHomeView(),
      binding: TenantHomeBinding(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: Paths.ROOM_DETAIL,
      page: () => const RoomDetailView(),
      binding: RoomDetailBinding(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: Paths.PAYMENT_QR,
      page: () => const PaymentQRView(),
      binding: PaymentQrBinding(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: Paths.CREATE_CONTRACT,
      page: () => const CreateContractView(),
      binding: CreateContractBinding(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: Paths.BILL_DETAIL,
      page: () => const BillDetailView(),
      binding: BillDetailBinding(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: Paths.REPAIR_REQUEST,
      page: () => const RepairRequestView(),
      binding: RepairRequestBinding(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: Paths.DASHBOARD,
      page: () => const DashboardView(),
      binding: DashboardBinding(),
      middlewares: [AuthMiddleware()],
    ),
  ];
}
