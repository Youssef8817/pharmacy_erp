<?php

namespace Database\Seeders;

use App\Models\ApiClient;
use App\Models\AvailabilityState;
use App\Models\Drug;
use App\Models\Pharmacy;
use App\Models\PurchaseInvoice;
use App\Models\PurchaseItem;
use App\Models\Sale;
use App\Models\SaleItem;
use App\Models\StockBatch;
use App\Models\StockMovement;
use App\Models\Supplier;
use App\Models\User;
use Carbon\Carbon;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Str;

class DemoDataSeeder extends Seeder
{
    /** Real Arabic drug names for demo */
    protected array $drugNames = [
        ['باراسيتامول 500 مجم', 'Paracetamol', 'paracetamol', 'tablet', '500mg'],
        ['أموكسيسيلين 500 مجم', 'Amoxicillin', 'amoxicillin', 'capsule', '500mg'],
        ['أوميب رايزول 20 مجم', 'Omeprazole', 'omeprazole', 'capsule', '20mg'],
        ['إلترازيتين 10 مجم', 'Cetirizine', 'cetirizine', 'tablet', '10mg'],
        ['أزيثرومايسين 500 مجم', 'Azithromycin', 'azithromycin', 'tablet', '500mg'],
        ['لوراتادين 10 مجم', 'Loratadine', 'loratadine', 'tablet', '10mg'],
        ['إيبوبروفين 400 مجم', 'Ibuprofen', 'ibuprofen', 'tablet', '400mg'],
        ['ميتفورمين 500 مجم', 'Metformin', 'metformin', 'tablet', '500mg'],
        ['أملوديبين 5 مجم', 'Amlodipine', 'amlodipine', 'tablet', '5mg'],
        ['سيمفاستاتين 20 مجم', 'Simvastatin', 'simvastatin', 'tablet', '20mg'],
        ['لوسارتان 50 مجم', 'Losartan', 'losartan', 'tablet', '50mg'],
        ['دايكلوفيناك 50 مجم', 'Diclofenac', 'diclofenac', 'tablet', '50mg'],
        ['رانيتيدين 150 مجم', 'Ranitidine', 'ranitidine', 'tablet', '150mg'],
        ['سالبوتامول 100 ميكروغرام', 'Salbutamol', 'salbutamol', 'inhaler', '100mcg'],
        ['بوديزونيد 200 ميكروغرام', 'Budesonide', 'budesonide', 'inhaler', '200mcg'],
        ['فلوتิกازون 250 ميكروغرام', 'Fluticasone', 'fluticasone', 'inhaler', '250mcg'],
        ['مونتلوكاست 10 مجم', 'Montelukast', 'montelukast', 'tablet', '10mg'],
        ['ديسلوراتادين 5 مجم', 'Desloratadine', 'desloratadine', 'tablet', '5mg'],
        ['فيفوكسيدين 120 مجم', 'Fexofenadine', 'fexofenadine', 'tablet', '120mg'],
        ['أتورفاستاتين 20 مجم', 'Atorvastatin', 'atorvastatin', 'tablet', '20mg'],
        ['إيزوميبرازول 20 مجم', 'Esomeprazole', 'esomeprazole', 'capsule', '20mg'],
        ['كلوبيدوجريل 75 مجم', 'Clopidogrel', 'clopidogrel', 'tablet', '75mg'],
        ['فالسارتان 80 مجم', 'Valsartan', 'valsartan', 'tablet', '80mg'],
        ['إينالابريل 10 مجم', 'Enalapril', 'enalapril', 'tablet', '10mg'],
        ['هيدروكلوروثيازيد 25 مجم', 'Hydrochlorothiazide', 'hydrochlorothiazide', 'tablet', '25mg'],
        ['بينابريل 5 مجم', 'Benazepril', 'benazepril', 'tablet', '5mg'],
        ['كانديسارتان 16 مجم', 'Candesartan', 'candesartan', 'tablet', '16mg'],
        ['إيربيسارتان 150 مجم', 'Irbesartan', 'irbesartan', 'tablet', '150mg'],
        ['تelmiSartan 40 مجم', 'Telmisartan', 'telmisartan', 'tablet', '40mg'],
        ['أومبيبرازول 20 مجم', 'Omeprazole', 'omeprazole', 'tablet', '20mg'],
        ['لانسوبرازول 30 مجم', 'Lansoprazole', 'lansoprazole', 'capsule', '30mg'],
        ['رابيبيرازول 20 مجم', 'Rabeprazole', 'rabeprazole', 'tablet', '20mg'],
        ['بيوتوبرازول 20 مجم', 'Pantoprazole', 'pantoprazole', 'tablet', '20mg'],
        ['تراكساميك 500 مجم', 'Tranexamic Acid', 'tranexamic_acid', 'tablet', '500mg'],
        ['بوسكوبلان 10 مجم', 'Hyoscine Butylbromide', 'hyoscine', 'tablet', '10mg'],
        ['ديسفلاتيل', 'Simethicone', 'simethicone', 'tablet', '125mg'],
        ['إيموديوم 2 مجم', 'Loperamide', 'loperamide', 'tablet', '2mg'],
        ['أوروسبازام 10 مجم', 'Hyoscine', 'hyoscine_nbutylbromide', 'tablet', '10mg'],
        ['فولتك 50 مجم', 'Diclofenac', 'diclofenac_sodium', 'tablet', '50mg'],
        ['فولتارين 75 مجم', 'Diclofenac', 'diclofenac_sodium', 'ampoule', '75mg'],
        ['فولتارين 25 مجم', 'Diclofenac', 'diclofenac_sodium', 'suppository', '25mg'],
        ['بنادول 500 مجم', 'Paracetamol', 'paracetamol', 'tablet', '500mg'],
        ['بنادول كولد وفلو', 'Paracetamol Cold & Flu', 'paracetamol_caffeine', 'tablet', '500mg'],
        ['بنادول ج extra', 'Paracetamol Extra', 'paracetamol_caffeine', 'tablet', '500mg'],
        ['إيفيسيرين 10 مجم', 'Efeverine', 'efeverine', 'tablet', '10mg'],
        ['مولتين فورتي', 'Multivitamin', 'multivitamin', 'tablet', '1'],
        ['فيتامينات ب مركب', 'Vitamin B Complex', 'vitamin_b_complex', 'tablet', '1'],
        ['فيتامين ج 500 مجم', 'Vitamin C', 'vitamin_c', 'tablet', '500mg'],
        ['فيتامين د 2000 وحدة', 'Vitamin D3', 'cholecalciferol', 'tablet', '2000iu'],
        ['كالسيوم 500 مجم', 'Calcium', 'calcium_carbonate', 'tablet', '500mg'],
        ['حديد 100 مجم', 'Iron', 'ferrous_sulfate', 'tablet', '100mg'],
        ['حمض فوليك 5 مجم', 'Folic Acid', 'folic_acid', 'tablet', '5mg'],
        ['أوميغا 3 1000 مجم', 'Omega 3', 'fish_oil', 'capsule', '1000mg'],
        ['كالسيوم وفيتامين د', 'Calcium + Vitamin D', 'calcium_vitamin_d', 'tablet', '500mg'],
        ['زنك 50 مجم', 'Zinc', 'zinc_sulfate', 'tablet', '50mg'],
        ['مغنيسيوم 300 مجم', 'Magnesium', 'magnesium_oxide', 'tablet', '300mg'],
        ['أومنيز 20 مجم', 'Omeprazole', 'omeprazole', 'capsule', '20mg'],
        ['كونترولوك 20 مجم', 'Pantoprazole', 'pantoprazole', 'tablet', '20mg'],
        ['لوسيك 20 مجم', 'Omeprazole', 'omeprazole', 'tablet', '20mg'],
        ['دوجماتيل 50 مجم', 'Sulpiride', 'sulpiride', 'tablet', '50mg'],
        ['ديوكساتين 60 مجم', 'Duloxetine', 'duloxetine', 'capsule', '60mg'],
        ['سيروكسات 20 مجم', 'Paroxetine', 'paroxetine', 'tablet', '20mg'],
        ['سيرترالين 50 مجم', 'Sertraline', 'sertraline', 'tablet', '50mg'],
        ['فلوكستين 20 مجم', 'Fluoxetine', 'fluoxetine', 'capsule', '20mg'],
        ['إسيتالوبرام 10 مجم', 'Escitalopram', 'escitalopram', 'tablet', '10mg'],
        ['ف락ستين 20 مجم', 'Fluoxetine', 'fluoxetine', 'tablet', '20mg'],
        ['ريبريزول 10 مجم', 'Escitalopram', 'escitalopram', 'tablet', '10mg'],
        ['زولفت 50 مجم', 'Sertraline', 'sertraline', 'tablet', '50mg'],
        ['باكسيل 20 مجم', 'Paroxetine', 'paroxetine', 'tablet', '20mg'],
        ['إيفكسور 75 مجم', 'Venlafaxine', 'venlafaxine', 'capsule', '75mg'],
        ['برياليز 150 مجم', 'Venlafaxine', 'venlafaxine', 'capsule', '150mg'],
        ['سيركودين 16 مجم', 'Betahistine', 'betahistine', 'tablet', '16mg'],
        ['ستوغيريد 25 مجم', 'Cinnarizine', 'cinnarizine', 'tablet', '25mg'],
        ['ديمين hydrinate 50 مجم', 'Dimenhydrinate', 'dimenhydrinate', 'tablet', '50mg'],
        ['بروميثازين 25 مجم', 'Promethazine', 'promethazine', 'tablet', '25mg'],
        ['أفوسين 250 مجم', 'Afosin', 'afosin', 'tablet', '250mg'],
        ['زيثروماكس 500 مجم', 'Azithromycin', 'azithromycin', 'tablet', '500mg'],
        ['كلارفوكس 500 مجم', 'Clarithromycin', 'clarithromycin', 'tablet', '500mg'],
        ['أوجمنتين 1 جم', 'Amoxicillin Clavulanate', 'amoxicillin_clavulanate', 'tablet', '1000mg'],
        ['أوجمنتين 625 مجم', 'Amoxicillin Clavulanate', 'amoxicillin_clavulanate', 'tablet', '625mg'],
        ['سيفوردين 250 مجم', 'Cefuroxime', 'cefuroxime', 'tablet', '250mg'],
        ['سيفكسيم 400 مجم', 'Cefixime', 'cefixime', 'tablet', '400mg'],
        ['سيفترياكسون 1 جم', 'Ceftriaxone', 'ceftriaxone', 'ampoule', '1000mg'],
        ['سيفيكسيم 200 مجم', 'Cefixime', 'cefixime', 'tablet', '200mg'],
        ['أزيثروميسين 250 مجم', 'Azithromycin', 'azithromycin', 'capsule', '250mg'],
        ['دوكسيسيكلين 100 مجم', 'Doxycycline', 'doxycycline', 'capsule', '100mg'],
        ['سيبروفلوكساسين 500 مجم', 'Ciprofloxacin', 'ciprofloxacin', 'tablet', '500mg'],
        ['ليفوفلوكساسين 500 مجم', 'Levofloxacin', 'levofloxacin', 'tablet', '500mg'],
        ['موكسيفلوكساسين 400 مجم', 'Moxifloxacin', 'moxifloxacin', 'tablet', '400mg'],
        ['أوجمنتين ب 듀و 625 مجم', 'Amoxicillin Clavulanate Duo', 'amoxicillin_clavulanate_duo', 'tablet', '625mg'],
        ['كلافوكس 625 مجم', 'Amoxicillin Clavulanate', 'amoxicillin_clavulanate', 'tablet', '625mg'],
        ['بيكلام دو', 'Omeprazole + Clarithromycin + Amoxicillin', 'h_pylori_pack', 'kit', '1'],
        ['إلفيز 500 مجم', 'Levofloxacin', 'levofloxacin', 'tablet', '500mg'],
        ['تافينيل 500 مجم', 'Paracetamol', 'paracetamol', 'tablet', '500mg'],
        ['بانيادول 500 مجم', 'Paracetamol', 'paracetamol', 'tablet', '500mg'],
        ['أدول 500 مجم', 'Paracetamol', 'paracetamol', 'tablet', '500mg'],
        ['بيبادول 120 مجم/5 مل', 'Paracetamol Pediatric', 'paracetamol_pediatric', 'syrup', '120mg'],
        ['كالبول 120 مجم/5 مل', 'Paracetamol Pediatric', 'paracetamol_pediatric', 'syrup', '120mg'],
        ['بنادول كولد وفلو ليلي', 'Paracetamol Night', 'paracetamol_night', 'tablet', '500mg'],
        ['سينارفيزين 25 مجم', 'Cinnarizine', 'cinnarizine', 'tablet', '25mg'],
        ['ستوجيرون 25 مجم', 'Cinnarizine', 'cinnarizine', 'tablet', '25mg'],
        ['فيرتون 16 مجم', 'Betahistine', 'betahistine', 'tablet', '16mg'],
        ['سيركودين 16 مجم', 'Betahistine', 'betahistine', 'tablet', '16mg'],
        ['إموتيل 10 مجم', 'Domperidone', 'domperidone', 'tablet', '10mg'],
        ['موتيليوم 10 مجم', 'Domperidone', 'domperidone', 'tablet', '10mg'],
        ['بريمبيران 10 مجم', 'Metoclopramide', 'metoclopramide', 'tablet', '10mg'],
        ['برازولام 0.5 مجم', 'Alprazolam', 'alprazolam', 'tablet', '0.5mg'],
        ['ديازيبام 5 مجم', 'Diazepam', 'diazepam', 'tablet', '5mg'],
        ['كلونازيبام 2 مجم', 'Clonazepam', 'clonazepam', 'tablet', '2mg'],
        ['لورازيبام 1 مجم', 'Lorazepam', 'lorazepam', 'tablet', '1mg'],
        ['زولبيدم 10 مجم', 'Zolpidem', 'zolpidem', 'tablet', '10mg'],
        ['زوبكلون 7.5 مجم', 'Zopiclone', 'zopiclone', 'tablet', '7.5mg'],
        ['ديكلوز one 75 مجم', 'Diclofenac', 'diclofenac', 'ampoule', '75mg'],
        ['فولتارين 25 مجم تحميل', 'Diclofenac', 'diclofenac', 'suppository', '25mg'],
        ['إيبوفين 400 مجم', 'Ibuprofen', 'ibuprofen', 'tablet', '400mg'],
        ['أدفيل 200 مجم', 'Ibuprofen', 'ibuprofen', 'tablet', '200mg'],
        ['نوروفين 200 مجم', 'Ibuprofen', 'ibuprofen', 'tablet', '200mg'],
        ['ديكلوفيناك 50 مجم', 'Diclofenac', 'diclofenac', 'tablet', '50mg'],
        ['أرتروفين 75 مجم', 'Diclofenac', 'diclofenac', 'tablet', '75mg'],
        ['أرتيك 75 مجم', 'Diclofenac', 'diclofenac', 'tablet', '75mg'],
        ['أرتيك 100 مجم', 'Diclofenac', 'diclofenac', 'suppository', '100mg'],
        ['موف 50 مجم', 'Diclofenac', 'diclofenac', 'tablet', '50mg'],
        ['فينسو 50 مجم', 'Diclofenac', 'diclofenac', 'tablet', '50mg'],
        ['أفوسين 250 مجم', 'Afosin', 'afosin', 'tablet', '250mg'],
        ['أفوسين 500 مجم', 'Afosin', 'afosin', 'tablet', '500mg'],
        ['سيفدين 250 مجم', 'Cefadroxil', 'cefadroxil', 'tablet', '250mg'],
        ['سيفدين 500 مجم', 'Cefadroxil', 'cefadroxil', 'tablet', '500mg'],
        ['أوجمنتين 듀و فورتي', 'Amoxicillin Clavulanate Forte', 'amoxicillin_clavulanate_forte', 'tablet', '1000mg'],
        ['أوجمنتين 듀و 375 مجم', 'Amoxicillin Clavulanate', 'amoxicillin_clavulanate', 'tablet', '375mg'],
        ['كلارفوكس 250 مجم', 'Clarithromycin', 'clarithromycin', 'tablet', '250mg'],
        ['كلاريثROMICIN 500 مجم', 'Clarithromycin', 'clarithromycin', 'tablet', '500mg'],
        ['كلاريبيد 250 مجم', 'Clarithromycin', 'clarithromycin', 'tablet', '250mg'],
        ['كلاريبيد 500 مجم', 'Clarithromycin', 'clarithromycin', 'tablet', '500mg'],
        ['إيثROMICIN 500 مجم', 'Erythromycin', 'erythromycin', 'tablet', '500mg'],
        ['إريسين 500 مجم', 'Erythromycin', 'erythromycin', 'tablet', '500mg'],
        ['كليندامايسين 300 مجم', 'Clindamycin', 'clindamycin', 'capsule', '300mg'],
        ['دالاسين 300 مجم', 'Clindamycin', 'clindamycin', 'capsule', '300mg'],
        ['دالاسين 150 مجم', 'Clindamycin', 'clindamycin', 'capsule', '150mg'],
        ['أوجمنتين 듀و 457 مجم/5 مل', 'Amoxicillin Clavulanate Pediatric', 'amoxicillin_clavulanate_pediatric', 'suspension', '457mg'],
        ['أوجمنتين 듀و 312.5 مجم/5 مل', 'Amoxicillin Clavulanate Pediatric', 'amoxicillin_clavulanate_pediatric', 'suspension', '312mg'],
    ];

    public function run(): void
    {
        // 3 Pharmacies
        $pharmacies = collect([
            ['name' => 'صيدلية الشفاء', 'address' => 'القاهرة، مصر الجديدة', 'phone' => '+20222795100', 'is_published' => true],
            ['name' => 'صيدلية النور', 'address' => 'الإسكندرية، سموحة', 'phone' => '+2035456789', 'is_published' => false],
            ['name' => 'صيدلية الرحمة', 'address' => 'الجيزة، الدقي', 'phone' => '+20233378899', 'is_published' => true],
        ])->map(fn ($data) => Pharmacy::create(array_merge($data, [
            'lat' => rand(29000000, 31000000) / 1000000,
            'lng' => rand(30000000, 32000000) / 1000000,
            'is_24h' => rand(0, 1),
            'working_hours' => ['sat' => ['09:00', '22:00'], 'sun' => ['09:00', '22:00']],
            'last_activity_at' => now()->subHours(rand(1, 48)),
        ])));

        // Create global drugs (100 drugs shared across all pharmacies)
        $assignedDrugs = array_slice($this->drugNames, 0, 100);
        $drugs = collect($assignedDrugs)->map(function ($drugData, $idx) {
            [$nameAr, $nameEn, $ingredient, $form, $strength] = $drugData;

            return Drug::create([
                'name_ar' => $nameAr,
                'name_en' => $nameEn,
                'active_ingredient' => $ingredient,
                'form' => $form,
                'strength' => $strength,
                'price' => rand(1500, 45000) / 100,
                'barcodes' => ['622'.str_pad($idx, 9, '0', STR_PAD_LEFT)],
                'deleted' => false,
            ]);
        });

        $pharmacies->each(function ($pharmacy) use ($drugs) {
            // Users: owner, pharmacist, cashier
            foreach (['owner' => 'المدير', 'pharmacist' => 'الصيدلي', 'cashier' => 'الكاشير'] as $role => $label) {
                User::create([
                    'pharmacy_id' => $pharmacy->id,
                    'name' => "$label {$pharmacy->name}",
                    'email' => Str::lower(str_replace(' ', '', $pharmacy->name)).".$role@pharmacy.test",
                    'password' => Hash::make('password'),
                    'role' => $role,
                ]);
            }

            // Supplier
            $supplier = Supplier::create([
                'pharmacy_id' => $pharmacy->id,
                'name' => "مورد {$pharmacy->name}",
                'phone' => '+20'.rand(100000000, 999999999),
                'address' => 'القاهرة، مصر',
            ]);

            // Stock batches for each drug (2-3 batches per drug with staggered expiry dates for FEFO testing)
            $drugs->each(function ($drug) use ($pharmacy, $supplier) {
                $batchCount = rand(2, 3);
                for ($b = 0; $b < $batchCount; $b++) {
                    $qty = rand(10, 100);
                    $expiry = Carbon::now()->addDays(rand(30, 365));
                    $unitCost = rand(1000, 30000) / 100;

                    $batch = StockBatch::create([
                        'pharmacy_id' => $pharmacy->id,
                        'drug_id' => $drug->id,
                        'batch_no' => "B{$pharmacy->id}{$drug->id}{$b}",
                        'expiry_date' => $expiry,
                        'qty' => $qty,
                    ]);

                    // Stock movement: receive
                    StockMovement::create([
                        'pharmacy_id' => $pharmacy->id,
                        'drug_id' => $drug->id,
                        'stock_batch_id' => $batch->id,
                        'type' => 'receive',
                        'qty_change' => $qty,
                        'ref' => 'PI-'.rand(1000, 9999),
                    ]);

                    // Purchase invoice + item
                    $invoice = PurchaseInvoice::create([
                        'pharmacy_id' => $pharmacy->id,
                        'supplier_id' => $supplier->id,
                        'total' => $qty * $unitCost,
                        'received_at' => now()->subDays(rand(1, 30)),
                    ]);
                    PurchaseItem::create([
                        'purchase_invoice_id' => $invoice->id,
                        'drug_id' => $drug->id,
                        'qty' => $qty,
                        'unit_cost' => $unitCost,
                    ]);
                }

                // Availability state (once per drug per pharmacy after all batches)
                $totalQty = StockBatch::where('pharmacy_id', $pharmacy->id)
                    ->where('drug_id', $drug->id)
                    ->where('expiry_date', '>=', today())
                    ->sum('qty');
                $status = $totalQty > 10 ? 'in_stock' : ($totalQty > 0 ? 'low' : 'out');
                AvailabilityState::create([
                    'pharmacy_id' => $pharmacy->id,
                    'drug_id' => $drug->id,
                    'status' => $status,
                    'previous_status' => null,
                    'price' => $drug->price,
                ]);

                // Sales history: 5-15 sales per drug over the past 30 days
                $saleCount = rand(5, 15);
                for ($s = 0; $s < $saleCount; $s++) {
                    $saleDate = now()->subDays(rand(0, 30))->subHours(rand(0, 23));
                    $saleQty = rand(1, 5);
                    $unitPrice = $drug->price;
                    $discount = rand(0, 1000) / 100;
                    $lineTotal = ($unitPrice * $saleQty) - $discount;

                    $sale = Sale::create([
                        'pharmacy_id' => $pharmacy->id,
                        'user_id' => User::where('pharmacy_id', $pharmacy->id)->inRandomOrder()->first()->id,
                        'total' => $lineTotal,
                        'discount' => $discount,
                        'created_at' => $saleDate,
                        'updated_at' => $saleDate,
                    ]);

                    // Find FEFO batch with enough stock
                    $batch = StockBatch::where('pharmacy_id', $pharmacy->id)
                        ->where('drug_id', $drug->id)
                        ->where('expiry_date', '>=', today())
                        ->where('qty', '>=', $saleQty)
                        ->orderBy('expiry_date', 'asc')
                        ->first();

                    if ($batch) {
                        $batch->decrement('qty', $saleQty);
                        StockMovement::create([
                            'pharmacy_id' => $pharmacy->id,
                            'drug_id' => $drug->id,
                            'stock_batch_id' => $batch->id,
                            'type' => 'sale',
                            'qty_change' => -$saleQty,
                            'ref' => "S{$sale->id}",
                        ]);
                    }

                    SaleItem::create([
                        'sale_id' => $sale->id,
                        'drug_id' => $drug->id,
                        'stock_batch_id' => $batch?->id,
                        'qty' => $saleQty,
                        'unit_price' => $unitPrice,
                        'created_at' => $saleDate,
                        'updated_at' => $saleDate,
                    ]);
                }

                // Update availability state to reflect current stock after sales
                $remainingQty = StockBatch::where('pharmacy_id', $pharmacy->id)
                    ->where('drug_id', $drug->id)
                    ->where('expiry_date', '>=', today())
                    ->sum('qty');
                $status = $remainingQty > 10 ? 'in_stock' : ($remainingQty > 0 ? 'low' : 'out');
                AvailabilityState::where('pharmacy_id', $pharmacy->id)
                    ->where('drug_id', $drug->id)
                    ->update([
                        'status' => $status,
                        'price' => $drug->price,
                        'updated_at' => now(),
                    ]);
            });
        });

        // API clients for public API consumers
        ApiClient::create([
            'key' => 'pharmacy-finder-key-2026',
            'consumer_name' => 'Pharmacy Finder App',
            'rate_limit' => 60,
        ]);
        ApiClient::create([
            'key' => 'partner-consumer-001',
            'consumer_name' => 'Partner Consumer',
            'rate_limit' => 30,
        ]);
    }
}
