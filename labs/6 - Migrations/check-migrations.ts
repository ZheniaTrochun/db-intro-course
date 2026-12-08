import { env } from './src/config/env.js';
import { createPool } from './src/db/pool.js';
import { createDb } from './src/db/index.js';
import {
	users,
	passengers,
	stations,
	carriageTypeList,
	routes,
	routeDays,
	carriages,
	seatTemplatesList,
	stops,
	trips,
	orders,
	ticketSegment,
	ticketSnapshot,
} from './src/db/schema.js';

const pool = createPool(env.DATABASE_URL);
const db = createDb(pool);

function must<T>(value: T | undefined, label: string): T {
	if (value === undefined) {
		throw new Error(`Expected inserted row for ${label}`);
	}
	return value;
}

async function main() {
	const [userRow] = await db
		.insert(users)
		.values({
			userName: 'demo_passenger',
			hashedPassword: 'hashed_password_placeholder',
			email: 'demo.passenger@example.com',
		})
		.returning();
	const user = must(userRow, 'users');

	const [passengerRow] = await db
		.insert(passengers)
		.values({
			userId: user.userId,
			passengerLastname: 'Коваленко',
			passengerName: 'Іван',
		})
		.returning();
	const passenger = must(passengerRow, 'passengers');

	const [fromStationRow, toStationRow] = await db
		.insert(stations)
		.values([
			{ stationName: 'Київ-Пасажирський', city: 'Київ' },
			{ stationName: 'Львів-Головний', city: 'Львів' },
		])
		.returning();
	const fromStation = must(fromStationRow, 'fromStation');
	const toStation = must(toStationRow, 'toStation');

	const [routeRow] = await db
		.insert(routes)
		.values({
			routeName: 'Київ — Львів',
			routeNumber: '743К',
			routeStatus: 'ACTIVE',
			trainType: 'INTERCITY',
		})
		.returning();
	const route = must(routeRow, 'routes');

	await db.insert(routeDays).values([
		{ routeId: route.routeId, dayOfWeek: 'MONDAY' },
		{ routeId: route.routeId, dayOfWeek: 'FRIDAY' },
	]);

	const [carriageTypeRow] = await db
		.insert(carriageTypeList)
		.values({
			carriageType: 'COUPE',
			carriageTypePriceMultiplier: 150,
		})
		.returning();
	const carriageType = must(carriageTypeRow, 'carriageTypeList');

	const [carriageRow] = await db
		.insert(carriages)
		.values({
			carriageTypeId: carriageType.carriageTypeId,
			routeId: route.routeId,
			carriageNumber: 1,
		})
		.returning();
	const carriage = must(carriageRow, 'carriages');

	const [seatTemplateRow] = await db
		.insert(seatTemplatesList)
		.values({
			carriageTypeId: carriageType.carriageTypeId,
			seatNumber: 1,
			isSide: false,
			tierType: 'DOWN',
		})
		.returning();
	const seatTemplate = must(seatTemplateRow, 'seatTemplatesList');

	const [fromStopRow, toStopRow] = await db
		.insert(stops)
		.values([
			{
				routeId: route.routeId,
				stationId: fromStation.stationId,
				stopOrder: 1,
				arrivalOffsetMinutes: 0,
				departureOffsetMinutes: 0,
			},
			{
				routeId: route.routeId,
				stationId: toStation.stationId,
				stopOrder: 2,
				arrivalOffsetMinutes: 140,
				departureOffsetMinutes: 145,
			},
		])
		.returning();
	const fromStop = must(fromStopRow, 'fromStop');
	const toStop = must(toStopRow, 'toStop');

	const departureTime = '2026-12-10T06:00:00Z';
	const arrivalTime = '2026-12-10T12:00:00Z';

	const [tripRow] = await db
		.insert(trips)
		.values({
			routeId: route.routeId,
			departureTime,
		})
		.returning();
	const trip = must(tripRow, 'trips');

	const [orderRow] = await db
		.insert(orders)
		.values({
			userId: user.userId,
		})
		.returning();
	const order = must(orderRow, 'orders');

	const [ticketRow] = await db
		.insert(ticketSegment)
		.values({
			orderId: order.orderId,
			passengerId: passenger.passengerId,
			tripId: trip.tripId,
			carriageId: carriage.carriageId,
			seatId: seatTemplate.seatId,
			fromStopId: fromStop.stopId,
			toStopId: toStop.stopId,
			fromStopOrder: 1,
			toStopOrder: 2,
			price: 24000,
		})
		.returning();
	const ticket = must(ticketRow, 'ticketSegment');

	await db.insert(ticketSnapshot).values({
		ticketId: ticket.ticketId,
		passengerLastname: passenger.passengerLastname,
		passengerName: passenger.passengerName,
		fromStationName: fromStation.stationName,
		toStationName: toStation.stationName,
		departureTime,
		arrivalTime,
	});

	const routesWithDays = await db.query.routes.findMany({
		with: { routeDays: true, stops: true },
	});

	const ordersWithTickets = await db.query.orders.findMany({
		with: {
			user: true,
			ticketSegments: {
				with: {
					ticketSnapshot: true,
					fromStop: true,
					toStop: true,
				},
			},
		},
	});

	console.log('Routes with route_days & stops:');
	console.log(JSON.stringify(routesWithDays, null, 2));
	console.log('Orders with user, ticket_segment, stops & snapshot:');
	console.log(JSON.stringify(ordersWithTickets, null, 2));
}

main()
	.catch(err => {
		console.error(err);
		process.exitCode = 1;
	})
	.finally(async () => {
		await pool.end();
	});