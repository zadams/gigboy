extends GutTest

# Unit tests for the OrderSystem
# Tests order creation, pickup, delivery, and scoring mechanics

var order_system: Node
var test_economy_data: Dictionary

func before_each():
	# Setup test environment
	order_system = OrderSystem
	test_economy_data = {
		"delivery": {
			"base_pay": {"food": 6, "groceries": 8, "pharmacy": 9},
			"tip_window_bonus_s": [10, 6, 3],
			"late_penalty": 4,
			"wrong_address_penalty": 6,
			"photo_ok_bonus": 2,
			"photo_bad_penalty": 2
		}
	}
	
	# Clear any existing orders
	order_system.active_orders.clear()
	order_system.completed_orders.clear()

func after_each():
	# Cleanup after each test
	order_system.active_orders.clear()
	order_system.completed_orders.clear()

func test_order_creation():
	# Test that orders are created with correct properties
	var order = order_system.create_order("test_vendor", 123, "food")
	
	assert_not_null(order, "Order should be created")
	assert_eq(order.vendor_id, "test_vendor", "Vendor ID should match")
	assert_eq(order.address, 123, "Address should match")
	assert_eq(order.gig_type, "food", "Gig type should match")
	assert_false(order.is_picked_up, "Order should not be picked up initially")
	assert_false(order.is_delivered, "Order should not be delivered initially")
	assert_true(order_system.active_orders.has(order), "Order should be in active orders")

func test_order_pickup():
	# Test order pickup functionality
	var order = order_system.create_order("test_vendor", 123, "food")
	
	var pickup_success = order_system.pickup_order(order)
	
	assert_true(pickup_success, "Pickup should succeed")
	assert_true(order.is_picked_up, "Order should be marked as picked up")
	assert_gt(order.pickup_time, 0, "Pickup time should be set")

func test_order_pickup_already_picked():
	# Test that picking up an already picked up order fails
	var order = order_system.create_order("test_vendor", 123, "food")
	order_system.pickup_order(order)
	
	var second_pickup = order_system.pickup_order(order)
	
	assert_false(second_pickup, "Second pickup should fail")

func test_order_delivery_on_time():
	# Test on-time delivery scoring
	var order = order_system.create_order("test_vendor", 123, "food")
	order_system.pickup_order(order)
	
	# Set a deadline in the future to simulate on-time delivery
	order.deadline = Time.get_time_dict_from_system()["hour"] * 3600.0 + Time.get_time_dict_from_system()["minute"] * 60.0 + 100
	
	var payment = order_system.deliver_order(order, 0.8)  # Good photo score
	
	assert_gt(payment, order.base_pay, "Payment should include bonus for on-time delivery")
	assert_true(order.is_delivered, "Order should be marked as delivered")
	assert_true(order_system.completed_orders.has(order), "Order should be in completed orders")
	assert_false(order_system.active_orders.has(order), "Order should not be in active orders")

func test_order_delivery_late():
	# Test late delivery penalty
	var order = order_system.create_order("test_vendor", 123, "food")
	order_system.pickup_order(order)
	
	# Set a deadline in the past to simulate late delivery
	order.deadline = Time.get_time_dict_from_system()["hour"] * 3600.0 + Time.get_time_dict_from_system()["minute"] * 60.0 - 100
	
	var payment = order_system.deliver_order(order, 0.8)
	
	assert_lt(payment, order.base_pay, "Payment should be reduced for late delivery")

func test_photo_bonus_calculation():
	# Test photo quality bonus/penalty
	var order = order_system.create_order("test_vendor", 123, "pharmacy")
	order.requires_photo = true
	order_system.pickup_order(order)
	order.deadline = Time.get_time_dict_from_system()["hour"] * 3600.0 + Time.get_time_dict_from_system()["minute"] * 60.0 + 100
	
	# Test good photo
	var good_payment = order_system.deliver_order(order, 0.8)
	order_system.completed_orders.clear()
	
	# Create new identical order for comparison
	var order2 = order_system.create_order("test_vendor", 123, "pharmacy")
	order2.requires_photo = true
	order_system.pickup_order(order2)
	order2.deadline = Time.get_time_dict_from_system()["hour"] * 3600.0 + Time.get_time_dict_from_system()["minute"] * 60.0 + 100
	
	# Test bad photo
	var bad_payment = order_system.deliver_order(order2, 0.2)
	
	assert_gt(good_payment, bad_payment, "Good photo should earn more than bad photo")

func test_gig_type_base_pay():
	# Test that different gig types have correct base pay
	var food_order = order_system.create_order("vendor1", 123, "food")
	var grocery_order = order_system.create_order("vendor2", 124, "groceries")
	var pharmacy_order = order_system.create_order("vendor3", 125, "pharmacy")
	
	assert_eq(food_order.base_pay, 6, "Food should have base pay of 6")
	assert_eq(grocery_order.base_pay, 8, "Groceries should have base pay of 8")
	assert_eq(pharmacy_order.base_pay, 9, "Pharmacy should have base pay of 9")

func test_pharmacy_requires_photo():
	# Test that pharmacy orders require photos
	var pharmacy_order = order_system.create_order("pharmacy", 123, "pharmacy")
	
	assert_true(pharmacy_order.requires_photo, "Pharmacy orders should require photos")

func test_order_expiration():
	# Test order expiration functionality
	var order = order_system.create_order("test_vendor", 123, "food")
	order.deadline = Time.get_time_dict_from_system()["hour"] * 3600.0 + Time.get_time_dict_from_system()["minute"] * 60.0 - 100  # Past deadline
	
	order_system.check_expired_orders()
	
	assert_false(order_system.active_orders.has(order), "Expired order should be removed from active orders")

func test_multiple_orders():
	# Test handling multiple orders
	var order1 = order_system.create_order("vendor1", 123, "food")
	var order2 = order_system.create_order("vendor2", 124, "groceries")
	var order3 = order_system.create_order("vendor3", 125, "pharmacy")
	
	assert_eq(order_system.active_orders.size(), 3, "Should have 3 active orders")
	
	order_system.pickup_order(order1)
	order_system.pickup_order(order2)
	
	var picked_up_count = 0
	for order in order_system.active_orders:
		if order.is_picked_up:
			picked_up_count += 1
	
	assert_eq(picked_up_count, 2, "Should have 2 picked up orders")

func test_minimum_payment():
	# Test that payment never goes below minimum
	var order = order_system.create_order("test_vendor", 123, "food")
	order_system.pickup_order(order)
	
	# Set very late deadline and bad photo to test minimum
	order.deadline = Time.get_time_dict_from_system()["hour"] * 3600.0 + Time.get_time_dict_from_system()["minute"] * 60.0 - 1000
	order.requires_photo = true
	
	var payment = order_system.deliver_order(order, 0.1)  # Very bad photo
	
	assert_gte(payment, 1, "Payment should never be less than 1")

func test_order_id_uniqueness():
	# Test that order IDs are unique
	var order1 = order_system.create_order("vendor1", 123, "food")
	await get_tree().create_timer(0.01).timeout  # Small delay to ensure different timestamps
	var order2 = order_system.create_order("vendor2", 124, "groceries")
	
	assert_ne(order1.id, order2.id, "Order IDs should be unique")