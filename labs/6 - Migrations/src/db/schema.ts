import {
	pgTable,
	foreignKey,
	primaryKey,
	unique,
	check,
	uuid,
	integer,
	timestamp,
	text,
	varchar,
	boolean,
	pgEnum,
} from 'drizzle-orm/pg-core';
import { sql } from 'drizzle-orm';

export const carriageType = pgEnum('carriage_type', ['COUPE', 'PLATZKART', 'LUX', 'SEAT']);
export const refundStatus = pgEnum('refund_status', ['PENDING', 'COMPLETED', 'REJECTED']);
export const routeStatus = pgEnum('route_status', ['ACTIVE', 'INACTIVE']);
export const dayOfWeek = pgEnum('day_of_week', [
	'MONDAY',
	'TUESDAY',
	'WEDNESDAY',
	'THURSDAY',
	'FRIDAY',
	'SATURDAY',
	'SUNDAY',
]);
export const ticketStatus = pgEnum('ticket_status', ['HELD', 'PAID', 'RETURNED', 'EXPIRED']);
export const tierType = pgEnum('tier_type', ['TOP', 'DOWN', 'SEAT']);
export const trainType = pgEnum('train_type', [
	'INTERCITY',
	'REGIONAL',
	'PASSENGER',
	'FAST',
	'FIRM',
]);
export const tripStatus = pgEnum('trip_status', [
	'SCHEDULED',
	'DEPARTED',
	'CANCELLED',
	'COMPLETED',
]);
export const userRole = pgEnum('user_role', ['PASSENGER', 'ADMIN', 'CONDUCTOR']);

export const ticketSegment = pgTable(
	'ticket_segment',
	{
		ticketId: uuid('ticket_id')
			.default(sql`uuidv7()`)
			.primaryKey()
			.notNull(),
		orderId: uuid('order_id').notNull(),
		passengerId: uuid('passenger_id').notNull(),
		tripId: uuid('trip_id').notNull(),
		carriageId: uuid('carriage_id').notNull(),
		seatId: uuid('seat_id').notNull(),
		fromStopId: uuid('from_stop_id').notNull(),
		toStopId: uuid('to_stop_id').notNull(),
		fromStopOrder: integer('from_stop_order').notNull(),
		toStopOrder: integer('to_stop_order').notNull(),
		ticketStatus: ticketStatus('ticket_status').default('HELD').notNull(),
		price: integer().notNull(),
		cancelledAt: timestamp('cancelled_at', { withTimezone: true, mode: 'string' }),
		boardedAt: timestamp('boarded_at', { withTimezone: true, mode: 'string' }),
		pdfUrl: text('pdf_url'),
	},
	table => [
		foreignKey({
			columns: [table.orderId],
			foreignColumns: [orders.orderId],
			name: 'ticket_segment_order_id_fkey',
		}).onDelete('restrict'),
		foreignKey({
			columns: [table.passengerId],
			foreignColumns: [passengers.passengerId],
			name: 'ticket_segment_passenger_id_fkey',
		}).onDelete('restrict'),
		foreignKey({
			columns: [table.tripId],
			foreignColumns: [trips.tripId],
			name: 'ticket_segment_trip_id_fkey',
		}).onDelete('restrict'),
		foreignKey({
			columns: [table.carriageId],
			foreignColumns: [carriages.carriageId],
			name: 'ticket_segment_carriage_id_fkey',
		}).onDelete('restrict'),
		foreignKey({
			columns: [table.seatId],
			foreignColumns: [seatTemplatesList.seatId],
			name: 'ticket_segment_seat_id_fkey',
		}).onDelete('restrict'),
		foreignKey({
			columns: [table.fromStopId],
			foreignColumns: [stops.stopId],
			name: 'ticket_segment_from_stop_id_fkey',
		}).onDelete('restrict'),
		foreignKey({
			columns: [table.toStopId],
			foreignColumns: [stops.stopId],
			name: 'ticket_segment_to_stop_id_fkey',
		}).onDelete('restrict'),
		check('ticket_segment_price_check', sql`price > 0`),
		check('chk_ticket_stop_order', sql`from_stop_order < to_stop_order`),
		check('chk_ticket_stops', sql`from_stop_id <> to_stop_id`),
	],
);

export const orders = pgTable(
	'orders',
	{
		orderId: uuid('order_id')
			.default(sql`uuidv7()`)
			.primaryKey()
			.notNull(),
		userId: uuid('user_id').notNull(),
		paymentTransactionId: text('payment_transaction_id'),
		createdAt: timestamp('created_at', { withTimezone: true, mode: 'string' })
			.defaultNow()
			.notNull(),
		holdExpiresAt: timestamp('hold_expires_at', { withTimezone: true, mode: 'string' }).default(
			sql`(now() + '00:10:00'::interval)`,
		),
		paidAt: timestamp('paid_at', { withTimezone: true, mode: 'string' }),
	},
	table => [
		foreignKey({
			columns: [table.userId],
			foreignColumns: [users.userId],
			name: 'orders_user_id_fkey',
		}).onDelete('restrict'),
		unique('orders_payment_transaction_id_key').on(table.paymentTransactionId),
		check('orders_hold_expires_at_check', sql`hold_expires_at >= created_at`),
	],
);

export const ticketSnapshot = pgTable(
	'ticket_snapshot',
	{
		ticketId: uuid('ticket_id').primaryKey().notNull(),
		passengerLastname: varchar('passenger_lastname', { length: 50 }).notNull(),
		passengerName: varchar('passenger_name', { length: 50 }).notNull(),
		fromStationName: varchar('from_station_name', { length: 100 }).notNull(),
		toStationName: varchar('to_station_name', { length: 100 }).notNull(),
		departureTime: timestamp('departure_time', { withTimezone: true, mode: 'string' }).notNull(),
		arrivalTime: timestamp('arrival_time', { withTimezone: true, mode: 'string' }).notNull(),
	},
	table => [
		foreignKey({
			columns: [table.ticketId],
			foreignColumns: [ticketSegment.ticketId],
			name: 'ticket_snapshot_ticket_id_fkey',
		}).onDelete('restrict'),
		check('chk_snapshot_times', sql`arrival_time > departure_time`),
	],
);

export const users = pgTable(
	'users',
	{
		userId: uuid('user_id')
			.default(sql`uuidv7()`)
			.primaryKey()
			.notNull(),
		userName: varchar('user_name', { length: 50 }).notNull(),
		hashedPassword: varchar('hashed_password', { length: 400 }).notNull(),
		email: varchar({ length: 100 }).notNull(),
		userRole: userRole('user_role').default('PASSENGER').notNull(),
	},
	table => [unique('users_email_key').on(table.email)],
);

export const passengers = pgTable(
	'passengers',
	{
		passengerId: uuid('passenger_id')
			.default(sql`uuidv7()`)
			.primaryKey()
			.notNull(),
		userId: uuid('user_id').notNull(),
		passengerLastname: varchar('passenger_lastname', { length: 50 }).notNull(),
		passengerName: varchar('passenger_name', { length: 50 }).notNull(),
	},
	table => [
		foreignKey({
			columns: [table.userId],
			foreignColumns: [users.userId],
			name: 'passengers_user_id_fkey',
		}).onDelete('cascade'),
	],
);

export const carriageTypeList = pgTable(
	'carriage_type_list',
	{
		carriageTypeId: uuid('carriage_type_id')
			.default(sql`uuidv7()`)
			.primaryKey()
			.notNull(),
		carriageType: carriageType('carriage_type').notNull(),
		carriageTypePriceMultiplier: integer('carriage_type_price_multiplier').default(100).notNull(),
	},
	table => [
		unique('carriage_type_list_carriage_type_key').on(table.carriageType),
		check(
			'carriage_type_list_carriage_type_price_multiplier_check',
			sql`carriage_type_price_multiplier > 0`,
		),
	],
);

export const carriages = pgTable(
	'carriages',
	{
		carriageId: uuid('carriage_id')
			.default(sql`uuidv7()`)
			.primaryKey()
			.notNull(),
		carriageTypeId: uuid('carriage_type_id').notNull(),
		routeId: uuid('route_id').notNull(),
		carriageNumber: integer('carriage_number').notNull(),
	},
	table => [
		foreignKey({
			columns: [table.carriageTypeId],
			foreignColumns: [carriageTypeList.carriageTypeId],
			name: 'carriages_carriage_type_id_fkey',
		}).onDelete('restrict'),
		foreignKey({
			columns: [table.routeId],
			foreignColumns: [routes.routeId],
			name: 'carriages_route_id_fkey',
		}).onDelete('cascade'),
		unique('uq_carriages_route_number').on(table.routeId, table.carriageNumber),
		check('carriages_carriage_number_check', sql`carriage_number > 0`),
	],
);

export const routes = pgTable(
	'routes',
	{
		routeId: uuid('route_id')
			.default(sql`uuidv7()`)
			.primaryKey()
			.notNull(),
		routeName: varchar('route_name', { length: 100 }).notNull(),
		baseSegmentPrice: integer('base_segment_price').default(50).notNull(),
		routeNumber: varchar('route_number', { length: 10 }).notNull(),
		routeStatus: routeStatus('route_status').default('INACTIVE').notNull(),
		trainType: trainType('train_type').default('INTERCITY').notNull(),
	},
	table => [
		unique('routes_route_number_key').on(table.routeNumber),
		check('routes_base_segment_price_check', sql`base_segment_price > 0`),
	],
);

export const routeDays = pgTable(
	'route_days',
	{
		routeId: uuid('route_id').notNull(),
		dayOfWeek: dayOfWeek('day_of_week').notNull(),
	},
	table => [
		primaryKey({ columns: [table.routeId, table.dayOfWeek] }),
		foreignKey({
			columns: [table.routeId],
			foreignColumns: [routes.routeId],
			name: 'route_days_route_id_fkey',
		}).onDelete('cascade'),
	],
);

export const stops = pgTable(
	'stops',
	{
		stopId: uuid('stop_id')
			.default(sql`uuidv7()`)
			.primaryKey()
			.notNull(),
		routeId: uuid('route_id').notNull(),
		stationId: uuid('station_id').notNull(),
		arrivalOffsetMinutes: integer('arrival_offset_minutes').notNull(),
		departureOffsetMinutes: integer('departure_offset_minutes').notNull(),
		stopOrder: integer('stop_order').notNull(),
	},
	table => [
		foreignKey({
			columns: [table.routeId],
			foreignColumns: [routes.routeId],
			name: 'stops_route_id_fkey',
		}).onDelete('cascade'),
		foreignKey({
			columns: [table.stationId],
			foreignColumns: [stations.stationId],
			name: 'stops_station_id_fkey',
		}).onDelete('restrict'),
		unique('uq_stops_route_order').on(table.stopOrder, table.routeId),
		unique('uq_stops_route_station').on(table.stationId, table.routeId),
		check('stops_arrival_offset_minutes_check', sql`arrival_offset_minutes >= 0`),
		check('stops_stop_order_check', sql`stop_order > 0`),
		check('chk_stops_offsets', sql`departure_offset_minutes >= arrival_offset_minutes`),
	],
);

export const seatTemplatesList = pgTable(
	'seat_templates_list',
	{
		seatId: uuid('seat_id')
			.default(sql`uuidv7()`)
			.primaryKey()
			.notNull(),
		carriageTypeId: uuid('carriage_type_id').notNull(),
		seatNumber: integer('seat_number').notNull(),
		isSide: boolean('is_side').notNull(),
		tierType: tierType('tier_type').default('DOWN').notNull(),
	},
	table => [
		foreignKey({
			columns: [table.carriageTypeId],
			foreignColumns: [carriageTypeList.carriageTypeId],
			name: 'seat_templates_list_carriage_type_id_fkey',
		}).onDelete('cascade'),
		unique('uq_seat_templates_type_number').on(table.seatNumber, table.carriageTypeId),
		check('seat_templates_list_seat_number_check', sql`seat_number > 0`),
	],
);

export const stations = pgTable(
	'stations',
	{
		stationId: uuid('station_id')
			.default(sql`uuidv7()`)
			.primaryKey()
			.notNull(),
		stationName: varchar('station_name', { length: 100 }).notNull(),
		city: varchar({ length: 50 }).notNull(),
	},
	table => [unique('uq_stations_name_city').on(table.stationName, table.city)],
);

export const trips = pgTable(
	'trips',
	{
		tripId: uuid('trip_id')
			.default(sql`uuidv7()`)
			.primaryKey()
			.notNull(),
		routeId: uuid('route_id').notNull(),
		departureTime: timestamp('departure_time', { withTimezone: true, mode: 'string' }).notNull(),
		tripStatus: tripStatus('trip_status').default('SCHEDULED').notNull(),
		delayMinutes: integer('delay_minutes').default(0).notNull(),
	},
	table => [
		foreignKey({
			columns: [table.routeId],
			foreignColumns: [routes.routeId],
			name: 'trips_route_id_fkey',
		}).onDelete('restrict'),
		unique('uq_trips_route_departure').on(table.routeId, table.departureTime),
		check('trips_delay_minutes_check', sql`delay_minutes >= 0`),
	],
);

export const refunds = pgTable(
	'refunds',
	{
		refundId: uuid('refund_id')
			.default(sql`uuidv7()`)
			.primaryKey()
			.notNull(),
		ticketId: uuid('ticket_id').notNull(),
		amount: integer().notNull(),
		reason: varchar({ length: 255 }),
		refundStatus: refundStatus('refund_status').default('COMPLETED').notNull(),
		createdAt: timestamp('created_at', { withTimezone: true, mode: 'string' })
			.defaultNow()
			.notNull(),
	},
	table => [
		foreignKey({
			columns: [table.ticketId],
			foreignColumns: [ticketSegment.ticketId],
			name: 'refunds_ticket_id_fkey',
		}).onDelete('restrict'),
		unique('refunds_ticket_id_key').on(table.ticketId),
		check('refunds_amount_check', sql`amount >= 0`),
	],
);
