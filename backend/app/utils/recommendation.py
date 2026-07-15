def get_recommendation(failure_type: str) -> str:
    recommendations = {
        "No Failure": "Mesin dalam kondisi normal. Tetap lakukan monitoring berkala.",
        "Power Failure": "Indikasi Power Failure. Periksa daya, motor, dan beban kerja mesin.",
        "Tool Wear Failure": "Indikasi Tool Wear Failure. Periksa tingkat keausan alat dan jadwalkan penggantian komponen.",
        "Overstrain Failure": "Indikasi Overstrain Failure. Kurangi beban kerja mesin dan periksa torsi.",
        "Heat Dissipation Failure": "Indikasi Heat Dissipation Failure. Periksa sistem pendinginan dan suhu proses.",
        "Random Failures": "Indikasi Random Failure. Lakukan inspeksi menyeluruh pada mesin."
    }
    return recommendations.get(failure_type, "Kondisi tidak diketahui. Lakukan inspeksi menyeluruh pada mesin.")
