ALTER TYPE "public"."schedule_rule" RENAME TO "day_of_week";--> statement-breakpoint
CREATE TABLE "orders" (
	"order_id" uuid PRIMARY KEY DEFAULT uuidv7() NOT NULL,
	"user_id" uuid NOT NULL,
	"payment_transaction_id" text,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	"hold_expires_at" timestamp with time zone DEFAULT (now() + '00:10:00'::interval),
	"paid_at" timestamp with time zone,
	CONSTRAINT "orders_payment_transaction_id_key" UNIQUE("payment_transaction_id"),
	CONSTRAINT "orders_hold_expires_at_check" CHECK (hold_expires_at >= created_at)
);
--> statement-breakpoint
CREATE TABLE "route_days" (
	"route_id" uuid NOT NULL,
	"day_of_week" "day_of_week" NOT NULL,
	CONSTRAINT "route_days_route_id_day_of_week_pk" PRIMARY KEY("route_id","day_of_week")
);
--> statement-breakpoint
CREATE TABLE "ticket_snapshot" (
	"ticket_id" uuid PRIMARY KEY NOT NULL,
	"passenger_lastname" varchar(50) NOT NULL,
	"passenger_name" varchar(50) NOT NULL,
	"from_station_name" varchar(100) NOT NULL,
	"to_station_name" varchar(100) NOT NULL,
	"departure_time" timestamp with time zone NOT NULL,
	"arrival_time" timestamp with time zone NOT NULL,
	CONSTRAINT "chk_snapshot_times" CHECK (arrival_time > departure_time)
);
--> statement-breakpoint
ALTER TABLE "ticket_segment" RENAME COLUMN "from_station_id" TO "from_stop_id";--> statement-breakpoint
ALTER TABLE "ticket_segment" RENAME COLUMN "to_station_id" TO "to_stop_id";--> statement-breakpoint
ALTER TABLE "ticket_segment" DROP CONSTRAINT "ticket_segment_payment_transaction_id_key";--> statement-breakpoint
ALTER TABLE "ticket_segment" DROP CONSTRAINT "chk_ticket_times";--> statement-breakpoint
ALTER TABLE "ticket_segment" DROP CONSTRAINT "chk_ticket_stations";--> statement-breakpoint
ALTER TABLE "carriage_type_list" DROP CONSTRAINT "carriage_type_list_number_of_seats_check";--> statement-breakpoint
ALTER TABLE "ticket_segment" DROP CONSTRAINT "ticket_segment_user_id_fkey";
--> statement-breakpoint
ALTER TABLE "ticket_segment" DROP CONSTRAINT "ticket_segment_from_station_id_fkey";
--> statement-breakpoint
ALTER TABLE "ticket_segment" DROP CONSTRAINT "ticket_segment_to_station_id_fkey";
--> statement-breakpoint
ALTER TABLE "routes" DROP COLUMN "schedule_rule";--> statement-breakpoint
ALTER TABLE "route_days" ALTER COLUMN "day_of_week" SET DATA TYPE text;--> statement-breakpoint
DROP TYPE "public"."day_of_week";--> statement-breakpoint
CREATE TYPE "public"."day_of_week" AS ENUM('MONDAY', 'TUESDAY', 'WEDNESDAY', 'THURSDAY', 'FRIDAY', 'SATURDAY', 'SUNDAY');--> statement-breakpoint
ALTER TABLE "route_days" ALTER COLUMN "day_of_week" SET DATA TYPE "public"."day_of_week" USING "day_of_week"::"public"."day_of_week";--> statement-breakpoint
ALTER TABLE "ticket_segment" ADD COLUMN "order_id" uuid NOT NULL;--> statement-breakpoint
ALTER TABLE "orders" ADD CONSTRAINT "orders_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "public"."users"("user_id") ON DELETE restrict ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "route_days" ADD CONSTRAINT "route_days_route_id_fkey" FOREIGN KEY ("route_id") REFERENCES "public"."routes"("route_id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "ticket_snapshot" ADD CONSTRAINT "ticket_snapshot_ticket_id_fkey" FOREIGN KEY ("ticket_id") REFERENCES "public"."ticket_segment"("ticket_id") ON DELETE restrict ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "ticket_segment" ADD CONSTRAINT "ticket_segment_order_id_fkey" FOREIGN KEY ("order_id") REFERENCES "public"."orders"("order_id") ON DELETE restrict ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "ticket_segment" ADD CONSTRAINT "ticket_segment_from_stop_id_fkey" FOREIGN KEY ("from_stop_id") REFERENCES "public"."stops"("stop_id") ON DELETE restrict ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "ticket_segment" ADD CONSTRAINT "ticket_segment_to_stop_id_fkey" FOREIGN KEY ("to_stop_id") REFERENCES "public"."stops"("stop_id") ON DELETE restrict ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "ticket_segment" DROP COLUMN "user_id";--> statement-breakpoint
ALTER TABLE "ticket_segment" DROP COLUMN "created_at";--> statement-breakpoint
ALTER TABLE "ticket_segment" DROP COLUMN "hold_expires_at";--> statement-breakpoint
ALTER TABLE "ticket_segment" DROP COLUMN "paid_at";--> statement-breakpoint
ALTER TABLE "ticket_segment" DROP COLUMN "payment_transaction_id";--> statement-breakpoint
ALTER TABLE "ticket_segment" DROP COLUMN "passenger_lastname";--> statement-breakpoint
ALTER TABLE "ticket_segment" DROP COLUMN "passenger_name";--> statement-breakpoint
ALTER TABLE "ticket_segment" DROP COLUMN "from_station_name";--> statement-breakpoint
ALTER TABLE "ticket_segment" DROP COLUMN "to_station_name";--> statement-breakpoint
ALTER TABLE "ticket_segment" DROP COLUMN "departure_time";--> statement-breakpoint
ALTER TABLE "ticket_segment" DROP COLUMN "arrival_time";--> statement-breakpoint
ALTER TABLE "carriage_type_list" DROP COLUMN "number_of_seats";--> statement-breakpoint
ALTER TABLE "ticket_segment" ADD CONSTRAINT "chk_ticket_stops" CHECK (from_stop_id <> to_stop_id);