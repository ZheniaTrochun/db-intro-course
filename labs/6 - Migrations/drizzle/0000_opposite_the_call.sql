
CREATE TYPE "public"."carriage_type" AS ENUM('COUPE', 'PLATZKART', 'LUX', 'SEAT');--> statement-breakpoint
CREATE TYPE "public"."refund_status" AS ENUM('PENDING', 'COMPLETED', 'REJECTED');--> statement-breakpoint
CREATE TYPE "public"."route_status" AS ENUM('ACTIVE', 'INACTIVE');--> statement-breakpoint
CREATE TYPE "public"."schedule_rule" AS ENUM('MONDAY', 'TUESDAY', 'WEDNESDAY', 'THURSDAY', 'FRIDAY', 'SATURDAY', 'SUNDAY', 'DAILY', 'WEEKDAYS', 'WEEKENDS');--> statement-breakpoint
CREATE TYPE "public"."ticket_status" AS ENUM('HELD', 'PAID', 'RETURNED', 'EXPIRED');--> statement-breakpoint
CREATE TYPE "public"."tier_type" AS ENUM('TOP', 'DOWN', 'SEAT');--> statement-breakpoint
CREATE TYPE "public"."train_type" AS ENUM('INTERCITY', 'REGIONAL', 'PASSENGER', 'FAST', 'FIRM');--> statement-breakpoint
CREATE TYPE "public"."trip_status" AS ENUM('SCHEDULED', 'DEPARTED', 'CANCELLED', 'COMPLETED');--> statement-breakpoint
CREATE TYPE "public"."user_role" AS ENUM('PASSENGER', 'ADMIN', 'CONDUCTOR');--> statement-breakpoint
CREATE TABLE "ticket_segment" (
	"ticket_id" uuid PRIMARY KEY DEFAULT uuidv7() NOT NULL,
	"user_id" uuid NOT NULL,
	"passenger_id" uuid NOT NULL,
	"trip_id" uuid NOT NULL,
	"seat_id" uuid NOT NULL,
	"carriage_id" uuid NOT NULL,
	"from_station_id" uuid NOT NULL,
	"to_station_id" uuid NOT NULL,
	"from_stop_order" integer NOT NULL,
	"to_stop_order" integer NOT NULL,
	"ticket_status" "ticket_status" DEFAULT 'HELD' NOT NULL,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	"hold_expires_at" timestamp with time zone DEFAULT (now() + '00:10:00'::interval),
	"paid_at" timestamp with time zone,
	"cancelled_at" timestamp with time zone,
	"price" integer NOT NULL,
	"payment_transaction_id" text,
	"pdf_url" text,
	"passenger_lastname" varchar(50) NOT NULL,
	"passenger_name" varchar(50) NOT NULL,
	"from_station_name" varchar(100) NOT NULL,
	"to_station_name" varchar(100) NOT NULL,
	"departure_time" timestamp with time zone NOT NULL,
	"arrival_time" timestamp with time zone NOT NULL,
	"boarded_at" timestamp with time zone,
	CONSTRAINT "ticket_segment_payment_transaction_id_key" UNIQUE("payment_transaction_id"),
	CONSTRAINT "ticket_segment_price_check" CHECK (price > 0),
	CONSTRAINT "chk_ticket_stop_order" CHECK (from_stop_order < to_stop_order),
	CONSTRAINT "chk_ticket_times" CHECK (arrival_time > departure_time),
	CONSTRAINT "chk_ticket_stations" CHECK (from_station_id <> to_station_id)
);
--> statement-breakpoint
CREATE TABLE "users" (
	"user_id" uuid PRIMARY KEY DEFAULT uuidv7() NOT NULL,
	"user_name" varchar(50) NOT NULL,
	"hashed_password" varchar(400) NOT NULL,
	"email" varchar(100) NOT NULL,
	"user_role" "user_role" DEFAULT 'PASSENGER' NOT NULL,
	CONSTRAINT "users_email_key" UNIQUE("email")
);
--> statement-breakpoint
CREATE TABLE "passengers" (
	"passenger_id" uuid PRIMARY KEY DEFAULT uuidv7() NOT NULL,
	"user_id" uuid NOT NULL,
	"passenger_lastname" varchar(50) NOT NULL,
	"passenger_name" varchar(50) NOT NULL
);
--> statement-breakpoint
CREATE TABLE "carriage_type_list" (
	"carriage_type_id" uuid PRIMARY KEY DEFAULT uuidv7() NOT NULL,
	"carriage_type" "carriage_type" NOT NULL,
	"carriage_type_price_multiplier" integer DEFAULT 100 NOT NULL,
	"number_of_seats" integer NOT NULL,
	CONSTRAINT "carriage_type_list_carriage_type_key" UNIQUE("carriage_type"),
	CONSTRAINT "carriage_type_list_carriage_type_price_multiplier_check" CHECK (carriage_type_price_multiplier > 0),
	CONSTRAINT "carriage_type_list_number_of_seats_check" CHECK (number_of_seats > 0)
);
--> statement-breakpoint
CREATE TABLE "carriages" (
	"carriage_id" uuid PRIMARY KEY DEFAULT uuidv7() NOT NULL,
	"carriage_type_id" uuid NOT NULL,
	"route_id" uuid NOT NULL,
	"carriage_number" integer NOT NULL,
	CONSTRAINT "uq_carriages_route_number" UNIQUE("route_id","carriage_number"),
	CONSTRAINT "carriages_carriage_number_check" CHECK (carriage_number > 0)
);
--> statement-breakpoint
CREATE TABLE "routes" (
	"route_id" uuid PRIMARY KEY DEFAULT uuidv7() NOT NULL,
	"route_name" varchar(100) NOT NULL,
	"base_segment_price" integer DEFAULT 50 NOT NULL,
	"route_number" varchar(10) NOT NULL,
	"route_status" "route_status" DEFAULT 'INACTIVE' NOT NULL,
	"schedule_rule" "schedule_rule" NOT NULL,
	"train_type" "train_type" DEFAULT 'INTERCITY' NOT NULL,
	CONSTRAINT "routes_route_number_key" UNIQUE("route_number"),
	CONSTRAINT "routes_base_segment_price_check" CHECK (base_segment_price > 0)
);
--> statement-breakpoint
CREATE TABLE "stops" (
	"stop_id" uuid PRIMARY KEY DEFAULT uuidv7() NOT NULL,
	"route_id" uuid NOT NULL,
	"station_id" uuid NOT NULL,
	"arrival_offset_minutes" integer NOT NULL,
	"departure_offset_minutes" integer NOT NULL,
	"stop_order" integer NOT NULL,
	CONSTRAINT "uq_stops_route_order" UNIQUE("stop_order","route_id"),
	CONSTRAINT "uq_stops_route_station" UNIQUE("station_id","route_id"),
	CONSTRAINT "stops_arrival_offset_minutes_check" CHECK (arrival_offset_minutes >= 0),
	CONSTRAINT "stops_stop_order_check" CHECK (stop_order > 0),
	CONSTRAINT "chk_stops_offsets" CHECK (departure_offset_minutes >= arrival_offset_minutes)
);
--> statement-breakpoint
CREATE TABLE "seat_templates_list" (
	"seat_id" uuid PRIMARY KEY DEFAULT uuidv7() NOT NULL,
	"carriage_type_id" uuid NOT NULL,
	"seat_number" integer NOT NULL,
	"is_side" boolean NOT NULL,
	"tier_type" "tier_type" DEFAULT 'DOWN' NOT NULL,
	CONSTRAINT "uq_seat_templates_type_number" UNIQUE("seat_number","carriage_type_id"),
	CONSTRAINT "seat_templates_list_seat_number_check" CHECK (seat_number > 0)
);
--> statement-breakpoint
CREATE TABLE "stations" (
	"station_id" uuid PRIMARY KEY DEFAULT uuidv7() NOT NULL,
	"station_name" varchar(100) NOT NULL,
	"city" varchar(50) NOT NULL,
	CONSTRAINT "uq_stations_name_city" UNIQUE("station_name","city")
);
--> statement-breakpoint
CREATE TABLE "trips" (
	"trip_id" uuid PRIMARY KEY DEFAULT uuidv7() NOT NULL,
	"route_id" uuid NOT NULL,
	"departure_time" timestamp with time zone NOT NULL,
	"trip_status" "trip_status" DEFAULT 'SCHEDULED' NOT NULL,
	"delay_minutes" integer DEFAULT 0 NOT NULL,
	CONSTRAINT "uq_trips_route_departure" UNIQUE("route_id","departure_time"),
	CONSTRAINT "trips_delay_minutes_check" CHECK (delay_minutes >= 0)
);
--> statement-breakpoint
CREATE TABLE "refunds" (
	"refund_id" uuid PRIMARY KEY DEFAULT uuidv7() NOT NULL,
	"ticket_id" uuid NOT NULL,
	"amount" integer NOT NULL,
	"reason" varchar(255),
	"refund_status" "refund_status" DEFAULT 'COMPLETED' NOT NULL,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	CONSTRAINT "refunds_ticket_id_key" UNIQUE("ticket_id"),
	CONSTRAINT "refunds_amount_check" CHECK (amount >= 0)
);
--> statement-breakpoint
ALTER TABLE "ticket_segment" ADD CONSTRAINT "ticket_segment_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "public"."users"("user_id") ON DELETE restrict ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "ticket_segment" ADD CONSTRAINT "ticket_segment_passenger_id_fkey" FOREIGN KEY ("passenger_id") REFERENCES "public"."passengers"("passenger_id") ON DELETE restrict ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "ticket_segment" ADD CONSTRAINT "ticket_segment_trip_id_fkey" FOREIGN KEY ("trip_id") REFERENCES "public"."trips"("trip_id") ON DELETE restrict ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "ticket_segment" ADD CONSTRAINT "ticket_segment_carriage_id_fkey" FOREIGN KEY ("carriage_id") REFERENCES "public"."carriages"("carriage_id") ON DELETE restrict ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "ticket_segment" ADD CONSTRAINT "ticket_segment_seat_id_fkey" FOREIGN KEY ("seat_id") REFERENCES "public"."seat_templates_list"("seat_id") ON DELETE restrict ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "ticket_segment" ADD CONSTRAINT "ticket_segment_from_station_id_fkey" FOREIGN KEY ("from_station_id") REFERENCES "public"."stations"("station_id") ON DELETE restrict ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "ticket_segment" ADD CONSTRAINT "ticket_segment_to_station_id_fkey" FOREIGN KEY ("to_station_id") REFERENCES "public"."stations"("station_id") ON DELETE restrict ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "passengers" ADD CONSTRAINT "passengers_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "public"."users"("user_id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "carriages" ADD CONSTRAINT "carriages_carriage_type_id_fkey" FOREIGN KEY ("carriage_type_id") REFERENCES "public"."carriage_type_list"("carriage_type_id") ON DELETE restrict ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "carriages" ADD CONSTRAINT "carriages_route_id_fkey" FOREIGN KEY ("route_id") REFERENCES "public"."routes"("route_id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "stops" ADD CONSTRAINT "stops_route_id_fkey" FOREIGN KEY ("route_id") REFERENCES "public"."routes"("route_id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "stops" ADD CONSTRAINT "stops_station_id_fkey" FOREIGN KEY ("station_id") REFERENCES "public"."stations"("station_id") ON DELETE restrict ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "seat_templates_list" ADD CONSTRAINT "seat_templates_list_carriage_type_id_fkey" FOREIGN KEY ("carriage_type_id") REFERENCES "public"."carriage_type_list"("carriage_type_id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "trips" ADD CONSTRAINT "trips_route_id_fkey" FOREIGN KEY ("route_id") REFERENCES "public"."routes"("route_id") ON DELETE restrict ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "refunds" ADD CONSTRAINT "refunds_ticket_id_fkey" FOREIGN KEY ("ticket_id") REFERENCES "public"."ticket_segment"("ticket_id") ON DELETE restrict ON UPDATE no action;
