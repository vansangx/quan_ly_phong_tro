abstract class Routes {
  Routes._();
  static const HOME = Paths.HOME;
  static const ROOM_DETAIL = Paths.ROOM_DETAIL;
  static const PAYMENT_QR = Paths.PAYMENT_QR;
  static const CREATE_CONTRACT = Paths.CREATE_CONTRACT;
  static const BILL_DETAIL = Paths.BILL_DETAIL;
  static const LOGIN = Paths.LOGIN;
  static const TENANT_HOME = Paths.TENANT_HOME;
  static const REPAIR_REQUEST = Paths.REPAIR_REQUEST;
  static const DASHBOARD = Paths.DASHBOARD;
  static const REGISTER = Paths.REGISTER;
}

abstract class Paths {
  Paths._();
  static const HOME = '/home';
  static const ROOM_DETAIL = '/room-detail';
  static const PAYMENT_QR = '/payment-qr';
  static const CREATE_CONTRACT = '/create-contract';
  static const BILL_DETAIL = '/bill-detail';
  static const LOGIN = '/login';
  static const TENANT_HOME = '/tenant-home';
  static const REPAIR_REQUEST = '/repair-request';
  static const DASHBOARD = '/dashboard';
  static const REGISTER = '/register';
}
