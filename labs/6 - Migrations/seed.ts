import "dotenv/config";
import { PrismaClient } from "./generated/prisma/client";
import { PrismaPg } from "@prisma/adapter-pg";

const adapter = new PrismaPg({ connectionString: process.env.DATABASE_URL });
const prisma = new PrismaClient({ adapter });

async function main() {
  await prisma.$connect();
  const classes = await prisma.car_class.createManyAndReturn({
    data: [
      { car_class_name: "Economy", base_fare: 40, price_per_km: 8, price_per_minute: 1.5 },
      { car_class_name: "Comfort", base_fare: 60, price_per_km: 11, price_per_minute: 2 },
      { car_class_name: "Business", base_fare: 100, price_per_km: 16, price_per_minute: 3 },
    ],
  });

  const makes = await prisma.car_make.createManyAndReturn({
    data: [{ make_name: "Toyota" }, { make_name: "Skoda" }, { make_name: "Hyundai" }],
  });

  const models = await prisma.car_model.createManyAndReturn({
    data: [
      { make_id: makes[0].make_id, model_name: "Camry" },
      { make_id: makes[1].make_id, model_name: "Octavia" },
      { make_id: makes[2].make_id, model_name: "Elantra" },
    ],
  });

  const locations = await prisma.location.createManyAndReturn({
    data: [
      { address: "вул. Хрещатик, 1, Київ" },
      { address: "просп. Перемоги, 37, Київ" },
      { address: "вул. Саксаганського, 12, Київ" },
    ],
  });

  
  const drivers = await prisma.driver.createManyAndReturn({
    data: [
      { first_name: "Іван", last_name: "Мельник", phone_number: "+380501110001", email: "ivan.melnyk@example.com", license_number: "KV100001", rating: 4.8, status: "AVAILABLE" },
      { first_name: "Олег", last_name: "Коваль", phone_number: "+380501110002", email: "oleg.koval@example.com", license_number: "KV100002", rating: 4.5, status: "BUSY" },
      { first_name: "Максим", last_name: "Бондар", phone_number: "+380501110003", email: "maksym.bondar@example.com", license_number: "KV100003", rating: 4.9, status: "OFFLINE" },
    ],
  });

  const passengers = await prisma.passenger.createManyAndReturn({
    data: [
      { first_name: "Анна", last_name: "Шевчук", phone_number: "+380671110001", email: "anna.shevchuk@example.com", rating: 4.7 },
      { first_name: "Марія", last_name: "Ткаченко", phone_number: "+380671110002", email: "maria.tkachenko@example.com", rating: 4.9 },
      { first_name: "Дмитро", last_name: "Лисенко", phone_number: "+380671110003", email: "dmytro.lysenko@example.com", rating: 4.2, isBlocked: true },
    ],
  });

  const cars = await prisma.car.createManyAndReturn({
    data: [
      { car_class_id: classes[0].car_class_id, model_id: models[0].model_id, license_plate: "AA1111KK", color: "white" },
      { car_class_id: classes[1].car_class_id, model_id: models[1].model_id, license_plate: "AA2222KK", color: "black" },
      { car_class_id: classes[2].car_class_id, model_id: models[2].model_id, license_plate: "AA3333KK", color: "silver" },
    ],
  });

  await prisma.driver_document.createMany({
    data: [
      { driver_id: drivers[0].driver_id, document_type: "passport", expires_at: new Date("2030-05-01") },
      { driver_id: drivers[1].driver_id, document_type: "driver_license", expires_at: new Date("2029-09-15") },
      { driver_id: drivers[2].driver_id, document_type: "insurance", expires_at: new Date("2027-12-31") },
    ],
  });

  
  const rides = await prisma.ride.createManyAndReturn({
    data: [
      {
        passenger_id: passengers[0].passenger_id,
        requested_car_class_id: classes[0].car_class_id,
        driver_id: drivers[0].driver_id,
        car_id: cars[0].car_id,
        pickup_location_id: locations[0].location_id,
        dropoff_location_id: locations[1].location_id,
        status: "COMPLETED",
        distance_km: 8.5,
        price: 108,
        accepted_at: new Date("2026-12-03T09:01:00Z"),
        started_at: new Date("2026-12-03T09:05:00Z"),
        finished_at: new Date("2026-12-03T09:25:00Z"),
      },
      {
        passenger_id: passengers[1].passenger_id,
        requested_car_class_id: classes[1].car_class_id,
        driver_id: drivers[1].driver_id,
        car_id: cars[1].car_id,
        pickup_location_id: locations[1].location_id,
        dropoff_location_id: locations[2].location_id,
        status: "COMPLETED",
        distance_km: 5.2,
        price: 130,
        accepted_at: new Date("2026-12-03T10:01:00Z"),
        started_at: new Date("2026-12-03T10:06:00Z"),
        finished_at: new Date("2026-12-03T10:20:00Z"),
      },
      {
        passenger_id: passengers[2].passenger_id,
        requested_car_class_id: classes[2].car_class_id,
        pickup_location_id: locations[2].location_id,
        dropoff_location_id: locations[0].location_id,
        status: "REQUESTED",
        price: 150,
      },
    ],
  });

  
  await prisma.payment.createMany({
    data: [
      { ride_id: rides[0].ride_id, amount: 108, payment_method: "CARD", status: "COMPLETED", transaction_reference: "TX-0001" },
      { ride_id: rides[1].ride_id, amount: 130, payment_method: "CASH", status: "COMPLETED" },
      { ride_id: rides[2].ride_id, amount: 150, payment_method: "CARD", status: "PENDING", transaction_reference: "TX-0003" },
    ],
  });

  await prisma.review.createMany({
    data: [
      { ride_id: rides[0].ride_id, author_type: "PASSENGER", rating: 5, review_comment: "Чудова поїздка!" },
      { ride_id: rides[0].ride_id, author_type: "DRIVER", rating: 5, review_comment: "Приємний пасажир" },
      { ride_id: rides[1].ride_id, author_type: "PASSENGER", rating: 4 },
    ],
  });

  console.log("Seed завершено");
}

main()
  .catch((e) => {
    console.error("Помилка seed:", e);
    process.exit(1);
  })
  .finally(() => prisma.$disconnect());