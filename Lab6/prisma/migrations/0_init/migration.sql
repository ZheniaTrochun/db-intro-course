-- CreateSchema
CREATE SCHEMA IF NOT EXISTS "public";

-- CreateTable
CREATE TABLE "category" (
    "categoryid" SERIAL NOT NULL,
    "name" VARCHAR(100) NOT NULL,
    "unitid" INTEGER NOT NULL,

    CONSTRAINT "category_pkey" PRIMARY KEY ("categoryid")
);

-- CreateTable
CREATE TABLE "customer" (
    "customerid" SERIAL NOT NULL,
    "username" VARCHAR(50) NOT NULL,
    "city" VARCHAR(50) NOT NULL,
    "street" VARCHAR(100) NOT NULL,
    "building" VARCHAR(10) NOT NULL,
    "phonenumber" VARCHAR(20) NOT NULL,

    CONSTRAINT "customer_pkey" PRIMARY KEY ("customerid")
);

-- CreateTable
CREATE TABLE "ingredient" (
    "ingredientid" SERIAL NOT NULL,
    "categoryid" INTEGER NOT NULL,
    "name" VARCHAR(50) NOT NULL,
    "price" DECIMAL(8,2) NOT NULL,
    "packsize" DECIMAL(8,3) NOT NULL,

    CONSTRAINT "ingredient_pkey" PRIMARY KEY ("ingredientid")
);

-- CreateTable
CREATE TABLE "itemquantity" (
    "itemquantityid" SERIAL NOT NULL,
    "orderid" INTEGER NOT NULL,
    "ingredientid" INTEGER NOT NULL,
    "quantity" INTEGER NOT NULL,
    "priceatorder" DECIMAL(8,2) NOT NULL,

    CONSTRAINT "itemquantity_pkey" PRIMARY KEY ("itemquantityid")
);

-- CreateTable
CREATE TABLE "orders" (
    "orderid" SERIAL NOT NULL,
    "customerid" INTEGER NOT NULL,
    "orderdate" DATE NOT NULL,

    CONSTRAINT "orders_pkey" PRIMARY KEY ("orderid")
);

-- CreateTable
CREATE TABLE "recipe" (
    "recipeid" SERIAL NOT NULL,
    "name" VARCHAR(100) NOT NULL,
    "equipmentnote" VARCHAR(100),

    CONSTRAINT "recipe_pkey" PRIMARY KEY ("recipeid")
);

-- CreateTable
CREATE TABLE "recipeitemquantity" (
    "recipeitemquantityid" SERIAL NOT NULL,
    "recipeid" INTEGER NOT NULL,
    "categoryid" INTEGER NOT NULL,
    "recipeitemamount" DECIMAL(8,3) NOT NULL,

    CONSTRAINT "recipeitemquantity_pkey" PRIMARY KEY ("recipeitemquantityid")
);

-- CreateTable
CREATE TABLE "recipetaste" (
    "recipetasteid" SERIAL NOT NULL,
    "recipeid" INTEGER NOT NULL,
    "tasteid" INTEGER NOT NULL,
    "intensity" VARCHAR(10) NOT NULL,

    CONSTRAINT "recipetaste_pkey" PRIMARY KEY ("recipetasteid")
);

-- CreateTable
CREATE TABLE "taste" (
    "tasteid" SERIAL NOT NULL,
    "name" VARCHAR(100) NOT NULL,

    CONSTRAINT "taste_pkey" PRIMARY KEY ("tasteid")
);

-- CreateTable
CREATE TABLE "unit" (
    "unitid" SERIAL NOT NULL,
    "unitname" VARCHAR(20) NOT NULL,

    CONSTRAINT "unit_pkey" PRIMARY KEY ("unitid")
);

-- CreateIndex
CREATE UNIQUE INDEX "itemquantity_orderid_ingredientid_key" ON "itemquantity"("orderid", "ingredientid");

-- CreateIndex
CREATE UNIQUE INDEX "recipeitemquantity_recipeid_categoryid_key" ON "recipeitemquantity"("recipeid", "categoryid");

-- CreateIndex
CREATE UNIQUE INDEX "recipetaste_recipeid_tasteid_key" ON "recipetaste"("recipeid", "tasteid");

-- CreateIndex
CREATE UNIQUE INDEX "unit_unitname_key" ON "unit"("unitname");

-- AddForeignKey
ALTER TABLE "category" ADD CONSTRAINT "category_unitid_fkey" FOREIGN KEY ("unitid") REFERENCES "unit"("unitid") ON DELETE NO ACTION ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "ingredient" ADD CONSTRAINT "ingredient_categoryid_fkey" FOREIGN KEY ("categoryid") REFERENCES "category"("categoryid") ON DELETE NO ACTION ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "itemquantity" ADD CONSTRAINT "itemquantity_ingredientid_fkey" FOREIGN KEY ("ingredientid") REFERENCES "ingredient"("ingredientid") ON DELETE NO ACTION ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "itemquantity" ADD CONSTRAINT "itemquantity_orderid_fkey" FOREIGN KEY ("orderid") REFERENCES "orders"("orderid") ON DELETE NO ACTION ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "orders" ADD CONSTRAINT "orders_customerid_fkey" FOREIGN KEY ("customerid") REFERENCES "customer"("customerid") ON DELETE NO ACTION ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "recipeitemquantity" ADD CONSTRAINT "recipeitemquantity_categoryid_fkey" FOREIGN KEY ("categoryid") REFERENCES "category"("categoryid") ON DELETE NO ACTION ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "recipeitemquantity" ADD CONSTRAINT "recipeitemquantity_recipeid_fkey" FOREIGN KEY ("recipeid") REFERENCES "recipe"("recipeid") ON DELETE NO ACTION ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "recipetaste" ADD CONSTRAINT "recipetaste_recipeid_fkey" FOREIGN KEY ("recipeid") REFERENCES "recipe"("recipeid") ON DELETE NO ACTION ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "recipetaste" ADD CONSTRAINT "recipetaste_tasteid_fkey" FOREIGN KEY ("tasteid") REFERENCES "taste"("tasteid") ON DELETE NO ACTION ON UPDATE NO ACTION;

