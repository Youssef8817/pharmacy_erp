<?php

namespace App\Http\Controllers;

use App\Http\Requests\StoreDrugRequest;
use App\Models\Drug;
use Illuminate\Http\Request;

class DrugController extends Controller
{
    public function index(Request $r)
    {
        $q = Drug::query();
        if ($s = $r->query('q')) {
            $q->where('name_ar', 'like', "%$s%")
                ->orWhere('name_en', 'like', "%$s%")
                ->orWhereJsonContains('barcodes', $s);
        }

        return $q->paginate(20);
    }

    public function store(StoreDrugRequest $request)
    {
        return Drug::create($request->validated());
    }

    public function show(Drug $drug)
    {
        return $drug;
    }

    public function update(Request $r, Drug $drug)
    {
        $drug->update($r->only(['name_ar', 'name_en', 'active_ingredient', 'form', 'strength', 'price', 'barcodes', 'deleted']));

        return $drug;
    }

    public function destroy(Drug $drug)
    {
        $drug->update(['deleted' => true]);

        return response()->json(['ok' => true]);
    }

    public function import(Request $r)
    {
        $r->validate(['file' => 'required|file']);
        $rows = array_map('str_getcsv', file($r->file('file')->getRealPath()));
        $header = array_shift($rows);
        $errors = [];
        $count = 0;

        foreach ($rows as $i => $row) {
            $data = array_combine($header, $row);
            try {
                Drug::create([
                    'name_ar' => $data['name_ar'],
                    'name_en' => $data['name_en'] ?? null,
                    'active_ingredient' => $data['active_ingredient'] ?? null,
                    'form' => $data['form'] ?? null,
                    'strength' => $data['strength'] ?? null,
                    'price' => $data['price'] ?? 0,
                    'barcodes' => isset($data['barcodes']) ? explode(';', $data['barcodes']) : null,
                ]);
                $count++;
            } catch (\Throwable $e) {
                $errors[] = ['row' => $i + 2, 'error' => $e->getMessage()];
            }
        }

        return response()->json(['imported' => $count, 'errors' => $errors]);
    }
}
