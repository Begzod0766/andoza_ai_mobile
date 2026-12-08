/// The short order number people see («#9999CBA5») instead of the full
/// server UUID: the first 8 characters, upper-cased. Same on the orders list
/// and the order status screen.
String shortOrderId(String id) =>
    '#${id.length > 8 ? id.substring(0, 8).toUpperCase() : id}';
