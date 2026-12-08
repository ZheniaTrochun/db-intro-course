import { relations } from 'drizzle-orm/relations';
import {
	users,
	ticketSegment,
	ticketSnapshot,
	orders,
	passengers,
	trips,
	carriages,
	seatTemplatesList,
	stations,
	carriageTypeList,
	routes,
	routeDays,
	stops,
	refunds,
} from './schema.js';

export const ticketSegmentRelations = relations(ticketSegment, ({ one }) => ({
	order: one(orders, {
		fields: [ticketSegment.orderId],
		references: [orders.orderId],
	}),
	passenger: one(passengers, {
		fields: [ticketSegment.passengerId],
		references: [passengers.passengerId],
	}),
	trip: one(trips, {
		fields: [ticketSegment.tripId],
		references: [trips.tripId],
	}),
	carriage: one(carriages, {
		fields: [ticketSegment.carriageId],
		references: [carriages.carriageId],
	}),
	seatTemplatesList: one(seatTemplatesList, {
		fields: [ticketSegment.seatId],
		references: [seatTemplatesList.seatId],
	}),
	fromStop: one(stops, {
		fields: [ticketSegment.fromStopId],
		references: [stops.stopId],
		relationName: 'ticketSegment_fromStopId_stops_stopId',
	}),
	toStop: one(stops, {
		fields: [ticketSegment.toStopId],
		references: [stops.stopId],
		relationName: 'ticketSegment_toStopId_stops_stopId',
	}),
	ticketSnapshot: one(ticketSnapshot),
	refund: one(refunds),
}));

export const ticketSnapshotRelations = relations(ticketSnapshot, ({ one }) => ({
	ticketSegment: one(ticketSegment, {
		fields: [ticketSnapshot.ticketId],
		references: [ticketSegment.ticketId],
	}),
}));

export const ordersRelations = relations(orders, ({ one, many }) => ({
	user: one(users, {
		fields: [orders.userId],
		references: [users.userId],
	}),
	ticketSegments: many(ticketSegment),
}));

export const usersRelations = relations(users, ({ many }) => ({
	passengers: many(passengers),
	orders: many(orders),
}));

export const passengersRelations = relations(passengers, ({ one, many }) => ({
	ticketSegments: many(ticketSegment),
	user: one(users, {
		fields: [passengers.userId],
		references: [users.userId],
	}),
}));

export const tripsRelations = relations(trips, ({ one, many }) => ({
	ticketSegments: many(ticketSegment),
	route: one(routes, {
		fields: [trips.routeId],
		references: [routes.routeId],
	}),
}));

export const carriagesRelations = relations(carriages, ({ one, many }) => ({
	ticketSegments: many(ticketSegment),
	carriageTypeList: one(carriageTypeList, {
		fields: [carriages.carriageTypeId],
		references: [carriageTypeList.carriageTypeId],
	}),
	route: one(routes, {
		fields: [carriages.routeId],
		references: [routes.routeId],
	}),
}));

export const seatTemplatesListRelations = relations(seatTemplatesList, ({ one, many }) => ({
	ticketSegments: many(ticketSegment),
	carriageTypeList: one(carriageTypeList, {
		fields: [seatTemplatesList.carriageTypeId],
		references: [carriageTypeList.carriageTypeId],
	}),
}));

export const stationsRelations = relations(stations, ({ many }) => ({
	stops: many(stops),
}));

export const carriageTypeListRelations = relations(carriageTypeList, ({ many }) => ({
	carriages: many(carriages),
	seatTemplatesLists: many(seatTemplatesList),
}));

export const routesRelations = relations(routes, ({ many }) => ({
	carriages: many(carriages),
	stops: many(stops),
	trips: many(trips),
	routeDays: many(routeDays),
}));

export const routeDaysRelations = relations(routeDays, ({ one }) => ({
	route: one(routes, {
		fields: [routeDays.routeId],
		references: [routes.routeId],
	}),
}));

export const stopsRelations = relations(stops, ({ one, many }) => ({
	route: one(routes, {
		fields: [stops.routeId],
		references: [routes.routeId],
	}),
	station: one(stations, {
		fields: [stops.stationId],
		references: [stations.stationId],
	}),
	ticketSegmentsFrom: many(ticketSegment, {
		relationName: 'ticketSegment_fromStopId_stops_stopId',
	}),
	ticketSegmentsTo: many(ticketSegment, {
		relationName: 'ticketSegment_toStopId_stops_stopId',
	}),
}));

export const refundsRelations = relations(refunds, ({ one }) => ({
	ticketSegment: one(ticketSegment, {
		fields: [refunds.ticketId],
		references: [ticketSegment.ticketId],
	}),
}));