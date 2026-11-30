<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <title>Laporan Data Warga</title>
    <style>
        @page {
            margin: 16mm 14mm 16mm 14mm;
        }
        body {
            font-family: DejaVu Sans, Arial, Helvetica, sans-serif;
            font-size: 9px;
            color: #1f2937;
            line-height: 1.4;
        }
        .header {
            text-align: center;
            border-bottom: 2px solid #1e3a8a;
            padding-bottom: 8px;
            margin-bottom: 12px;
        }
        .header h1 {
            margin: 0;
            font-size: 15px;
            color: #1e3a8a;
            letter-spacing: 0.5px;
            text-transform: uppercase;
        }
        .header p {
            margin: 3px 0 0;
            font-size: 9.5px;
            color: #4b5563;
        }
        .meta-table {
            width: 100%;
            border-collapse: collapse;
            margin-bottom: 10px;
            font-size: 8.5px;
        }
        .meta-table td {
            padding: 2px 4px;
            vertical-align: top;
        }
        .meta-label {
            width: 110px;
            font-weight: bold;
            color: #374151;
        }
        .data-table {
            width: 100%;
            border-collapse: collapse;
            margin-top: 4px;
        }
        .data-table th {
            background-color: #1e3a8a;
            color: #ffffff;
            font-weight: bold;
            text-align: left;
            padding: 6px 5px;
            border: 1px solid #1e3a8a;
            font-size: 8.5px;
        }
        .data-table td {
            padding: 5px;
            border: 1px solid #d1d5db;
            vertical-align: top;
            font-size: 8.5px;
            word-wrap: break-word;
        }
        .data-table tbody tr:nth-child(even) {
            background-color: #f9fafb;
        }
        .text-center {
            text-align: center;
        }
        .nowrap {
            white-space: nowrap;
        }
        .badge {
            display: inline-block;
            padding: 2px 6px;
            border-radius: 3px;
            font-size: 7.5px;
            font-weight: bold;
        }
        .badge-aktif {
            background-color: #dcfce7;
            color: #166534;
        }
        .badge-pindah {
            background-color: #fef3c7;
            color: #92400e;
        }
        .badge-meninggal {
            background-color: #fee2e2;
            color: #991b1b;
        }
        .muted {
            color: #6b7280;
            font-size: 7.5px;
        }
        .footer {
            margin-top: 14px;
            font-size: 8px;
            color: #6b7280;
            text-align: right;
        }
    </style>
</head>
<body>
    <div class="header">
        <h1>Laporan Daftar Data Warga</h1>
        <p>Sistem Aplikasi Manajemen Data Warga &mdash; Administrasi Kependudukan</p>
    </div>

    <table class="meta-table">
        <tr>
            <td class="meta-label">Tanggal Cetak</td>
            <td>: {{ $printedAt }}</td>
            <td class="meta-label">Total Data</td>
            <td>: {{ $wargas->count() }} Warga</td>
        </tr>
        <tr>
            <td class="meta-label">Filter Aktif</td>
            <td colspan="3">: {{ $filterSummary }}</td>
        </tr>
    </table>

    <table class="data-table">
        <thead>
            <tr>
                <th class="text-center" style="width: 24px;">No</th>
                <th style="width: 105px;">NIK</th>
                <th style="width: 120px;">Nama Lengkap</th>
                <th style="width: 115px;">No. KK / Kepala Keluarga</th>
                <th style="width: 72px;">Hubungan</th>
                <th style="width: 64px;">Jenis Kelamin</th>
                <th>Alamat (RT/RW)</th>
                <th class="text-center" style="width: 58px;">Status</th>
            </tr>
        </thead>
        <tbody>
            @forelse ($wargas as $index => $warga)
                @php
                    $kk = $warga->kartuKeluarga;
                    $statusClass = match ($warga->status_warga) {
                        'Aktif' => 'badge-aktif',
                        'Pindah' => 'badge-pindah',
                        'Meninggal' => 'badge-meninggal',
                        default => '',
                    };
                @endphp
                <tr>
                    <td class="text-center">{{ $index + 1 }}</td>
                    <td class="nowrap">{{ $warga->nik }}</td>
                    <td>
                        <strong>{{ $warga->nama_lengkap }}</strong><br>
                        <span class="muted">{{ $warga->tempat_lahir }}, {{ $warga->tanggal_lahir?->format('d-m-Y') }}</span>
                    </td>
                    <td>
                        <span class="nowrap">{{ $kk?->nomor_kk ?? '-' }}</span><br>
                        <span class="muted">{{ $kk?->nama_kepala_keluarga ?? '-' }}</span>
                    </td>
                    <td>{{ $warga->hubungan_keluarga }}</td>
                    <td class="nowrap">{{ $warga->jenis_kelamin }}</td>
                    <td>
                        @if ($kk)
                            {{ $kk->alamat }}, RT {{ $kk->rt }}/RW {{ $kk->rw }}, {{ $kk->kelurahan }}, {{ $kk->kecamatan }}
                        @else
                            -
                        @endif
                    </td>
                    <td class="text-center">
                        <span class="badge {{ $statusClass }}">{{ $warga->status_warga }}</span>
                    </td>
                </tr>
            @empty
                <tr>
                    <td colspan="8" class="text-center" style="padding: 14px; color: #6b7280;">
                        Tidak ada data warga yang sesuai dengan kriteria filter.
                    </td>
                </tr>
            @endforelse
        </tbody>
    </table>

    <div class="footer">
        Dicetak otomatis melalui Aplikasi Manajemen Data Warga pada {{ $printedAt }}
    </div>
</body>
</html>
