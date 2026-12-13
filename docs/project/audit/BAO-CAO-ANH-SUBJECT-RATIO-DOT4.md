# AUDIT-046-SUBJRATIO — Tỷ lệ chủ thể 80 ảnh đợt 4

**Nhánh:** `arena/fcf9bec8-microview` · **Ngày:** 2026-12-11 · **Nguồn:** tám pack `assets/data/packs/*_10.json` tại commit cơ sở `f47f3450f180d3053c4092fb83716faee57c3b65`. Không sửa ảnh.

## Phương pháp và giới hạn

- Lấy đúng 10 đường dẫn `image` từ từng pack: `sea_creatures`, `europe_countries`, `world_figures`, `space`, `reptiles`, `landmarks`, `vietnamese_alphabet` (pack phần 2) và `world_fairy_tales`. Đọc từng ảnh bằng Pillow, chuyển RGB.
- Để so sánh trực tiếp THƯ-42, vùng khác nền là pixel có `min(R,G,B) < 215`; `bbox = mask.getbbox()` (tọa độ phải/dưới loại trừ), tỷ lệ = `100 × (bottom − top) / chiều cao canvas`. Đây là **chiều cao bbox**, không phải diện tích pixel hay tỷ lệ diện tích bbox. Pixel nhạt gần trắng có thể bị bỏ sót; bóng, chữ, vật phụ và nhiễu tối có thể làm bbox lớn. Chưa tách nền màu tổng quát hoặc phân đoạn ngữ nghĩa, nên chỉ là phép xấp xỉ và cần kiểm bằng mắt trước khi thực hiện.
- Phân loại theo nhóm để tái lập: cờ châu Âu, công trình, chữ cái = phẳng; sinh vật, nhân vật, không gian và cảnh cổ tích = thân (bao gồm cả bố cục nhiều vật). Đây là giả định phân loại, không khẳng định hình dáng từng ảnh; owner có thể điều chỉnh. Ngưỡng bao gồm cả hai đầu, xét số đo chưa làm tròn: phẳng 55–60%, thân 60–65%.
- Đề xuất hệ số `s = mục tiêu / tỷ lệ đo`, mục tiêu giữa khoảng: 57,5% phẳng; 62,5% thân. THẤP: crop/zoom hoặc render lại với `s > 1`; CAO: thu nhỏ chủ thể và pad nền với `s < 1`; ĐẠT: giữ nguyên. Hệ số chỉ áp dụng nếu bbox co giãn đồng đều quanh tâm, nền tái tạo sạch và không bị cắt; nếu cạnh rộng bị cắt hoặc bbox gồm chữ/đạo cụ, render lại và đo lại thay vì crop máy móc. Đây là đề xuất, không sửa file.

## Tổng hợp

| Nhóm | Phân loại | ĐẠT | THẤP | CAO | Tỷ lệ đạt |
|---|---|---:|---:|---:|---:|
| sea_creatures | thân | 4 | 6 | 0 | 4/10 (40%) |
| europe_countries | phẳng | 0 | 10 | 0 | 0/10 (0%) |
| world_figures | thân | 10 | 0 | 0 | 10/10 (100%) |
| space | thân | 1 | 9 | 0 | 1/10 (10%) |
| reptiles | thân | 0 | 9 | 1 | 0/10 (0%) |
| landmarks | phẳng | 2 | 3 | 5 | 2/10 (20%) |
| vietnamese_alphabet | phẳng | 1 | 3 | 6 | 1/10 (10%) |
| world_fairy_tales | thân | 0 | 10 | 0 | 0/10 (0%) |
| **Tổng phẳng** | phẳng | **3** | 16 | 11 | **3/30 (10.0%)** |
| **Tổng thân** | thân | **15** | 34 | 1 | **15/50 (30.0%)** |

## Bảng đo và hành động từng ảnh

Các bbox là `(trái, trên, phải, dưới)` theo pixel; scale là hệ số nhân, không phải phần trăm cần cộng. Tỷ lệ hiển thị 2 chữ số thập phân; phân loại dùng giá trị đầy đủ.

### sea_creatures

| ID | Canvas | BBox | Chiều cao | Loại | Kết quả | Hành động / hệ số |
|---|---|---|---:|---|---|---|
| `bio_sea_shark_001` | 1024×1024 | (138, 262, 886, 763) | 48.93% | thân | THẤP | Crop/zoom hoặc re-render ×1.2774 |
| `bio_sea_octopus_001` | 1024×1024 | (198, 229, 826, 795) | 55.27% | thân | THẤP | Crop/zoom hoặc re-render ×1.1307 |
| `bio_sea_starfish_001` | 1024×1024 | (181, 194, 842, 830) | 62.11% | thân | ĐẠT | Giữ nguyên |
| `bio_sea_jellyfish_001` | 1024×1024 | (250, 194, 773, 830) | 62.11% | thân | ĐẠT | Giữ nguyên |
| `bio_sea_clownfish_001` | 1024×1024 | (170, 245, 854, 779) | 52.15% | thân | THẤP | Crop/zoom hoặc re-render ×1.1985 |
| `bio_sea_seaturtle_001` | 1024×1024 | (138, 284, 887, 740) | 44.53% | thân | THẤP | Crop/zoom hoặc re-render ×1.4035 |
| `bio_sea_lobster_001` | 1024×1024 | (194, 194, 832, 830) | 62.11% | thân | ĐẠT | Giữ nguyên |
| `bio_sea_seahorse_001` | 1024×1024 | (360, 194, 664, 830) | 62.11% | thân | ĐẠT | Giữ nguyên |
| `bio_sea_stingray_001` | 1024×1024 | (68, 272, 958, 752) | 46.88% | thân | THẤP | Crop/zoom hoặc re-render ×1.3333 |
| `bio_sea_coral_001` | 1024×1024 | (202, 212, 822, 812) | 58.59% | thân | THẤP | Crop/zoom hoặc re-render ×1.0667 |

### europe_countries

| ID | Canvas | BBox | Chiều cao | Loại | Kết quả | Hành động / hệ số |
|---|---|---|---:|---|---|---|
| `geo_eur_france_001` | 1024×1024 | (380, 289, 670, 728) | 42.87% | phẳng | THẤP | Crop/zoom hoặc re-render ×1.3412 |
| `geo_eur_germany_001` | 1024×1024 | (269, 294, 763, 716) | 41.21% | phẳng | THẤP | Crop/zoom hoặc re-render ×1.3953 |
| `geo_eur_italy_001` | 1024×1024 | (288, 346, 768, 689) | 33.50% | phẳng | THẤP | Crop/zoom hoặc re-render ×1.7166 |
| `geo_eur_spain_001` | 1024×1024 | (332, 299, 704, 710) | 40.14% | phẳng | THẤP | Crop/zoom hoặc re-render ×1.4326 |
| `geo_eur_netherlands_001` | 1024×1024 | (372, 317, 723, 709) | 38.28% | phẳng | THẤP | Crop/zoom hoặc re-render ×1.5020 |
| `geo_eur_united_kingdom_001` | 1024×1024 | (336, 291, 708, 721) | 41.99% | phẳng | THẤP | Crop/zoom hoặc re-render ×1.3693 |
| `geo_eur_switzerland_001` | 1024×1024 | (319, 324, 724, 698) | 36.52% | phẳng | THẤP | Crop/zoom hoặc re-render ×1.5743 |
| `geo_eur_greece_001` | 1024×1024 | (266, 355, 758, 661) | 29.88% | phẳng | THẤP | Crop/zoom hoặc re-render ×1.9242 |
| `geo_eur_portugal_001` | 1024×1024 | (336, 282, 689, 712) | 41.99% | phẳng | THẤP | Crop/zoom hoặc re-render ×1.3693 |
| `geo_eur_sweden_001` | 1024×1024 | (292, 358, 724, 668) | 30.27% | phẳng | THẤP | Crop/zoom hoặc re-render ×1.8994 |

### world_figures

| ID | Canvas | BBox | Chiều cao | Loại | Kết quả | Hành động / hệ số |
|---|---|---|---:|---|---|---|
| `his_wfig_einstein_001` | 1024×1024 | (392, 195, 631, 829) | 61.91% | thân | ĐẠT | Giữ nguyên |
| `his_wfig_mariecurie_001` | 1024×1024 | (370, 195, 654, 828) | 61.82% | thân | ĐẠT | Giữ nguyên |
| `his_wfig_isaacnewton_001` | 1024×1024 | (347, 195, 677, 829) | 61.91% | thân | ĐẠT | Giữ nguyên |
| `his_wfig_thomasedison_001` | 1024×1024 | (346, 195, 678, 829) | 61.91% | thân | ĐẠT | Giữ nguyên |
| `his_wfig_leonardodavinci_001` | 1024×1024 | (371, 195, 652, 828) | 61.82% | thân | ĐẠT | Giữ nguyên |
| `his_wfig_mozart_001` | 1024×1024 | (345, 195, 678, 828) | 61.82% | thân | ĐẠT | Giữ nguyên |
| `his_wfig_beethoven_001` | 1024×1024 | (393, 195, 630, 829) | 61.91% | thân | ĐẠT | Giữ nguyên |
| `his_wfig_pasteur_001` | 1024×1024 | (357, 195, 666, 828) | 61.82% | thân | ĐẠT | Giữ nguyên |
| `his_wfig_janegoodall_001` | 1024×1024 | (345, 196, 678, 828) | 61.72% | thân | ĐẠT | Giữ nguyên |
| `his_wfig_florencenightingale_001` | 1024×1024 | (355, 196, 669, 828) | 61.72% | thân | ĐẠT | Giữ nguyên |

### space

| ID | Canvas | BBox | Chiều cao | Loại | Kết quả | Hành động / hệ số |
|---|---|---|---:|---|---|---|
| `sci_spa_he_mat_trau_001` | 1024×1024 | (78, 313, 945, 711) | 38.87% | thân | THẤP | Crop/zoom hoặc re-render ×1.6080 |
| `sci_spa_sao_hoa_001` | 1024×1024 | (271, 276, 752, 751) | 46.39% | thân | THẤP | Crop/zoom hoặc re-render ×1.3474 |
| `sci_spa_sao_thu_001` | 1024×1024 | (79, 307, 944, 716) | 39.94% | thân | THẤP | Crop/zoom hoặc re-render ×1.5648 |
| `sci_spa_sao_chom_hayley_001` | 1024×1024 | (90, 316, 943, 694) | 36.91% | thân | THẤP | Crop/zoom hoặc re-render ×1.6931 |
| `sci_spa_thien_ga_andromeda_001` | 1024×1024 | (95, 325, 932, 707) | 37.30% | thân | THẤP | Crop/zoom hoặc re-render ×1.6754 |
| `sci_spa_ve_sat_nhan_tao_001` | 1024×1024 | (79, 348, 944, 676) | 32.03% | thân | THẤP | Crop/zoom hoặc re-render ×1.9512 |
| `sci_spa_tau_khong_gian_apollo11_001` | 1024×1024 | (82, 246, 940, 776) | 51.76% | thân | THẤP | Crop/zoom hoặc re-render ×1.2075 |
| `sci_spa_trai_khong_gian_iss_001` | 1024×1024 | (77, 313, 945, 712) | 38.96% | thân | THẤP | Crop/zoom hoặc re-render ×1.6040 |
| `sci_spa_vang_dai_tieng_hanh_tinh_001` | 1024×1024 | (71, 359, 952, 665) | 29.88% | thân | THẤP | Crop/zoom hoặc re-render ×2.0915 |
| `sci_spa_phi_hien_gia_001` | 1024×1024 | (239, 201, 785, 821) | 60.55% | thân | ĐẠT | Giữ nguyên |

### reptiles

| ID | Canvas | BBox | Chiều cao | Loại | Kết quả | Hành động / hệ số |
|---|---|---|---:|---|---|---|
| `bio_rep_freshwater_crocodile_001` | 1024×1024 | (45, 402, 932, 703) | 29.39% | thân | THẤP | Crop/zoom hoặc re-render ×2.1262 |
| `bio_rep_leopard_gecko_001` | 1024×1024 | (74, 346, 986, 704) | 34.96% | thân | THẤP | Crop/zoom hoặc re-render ×1.7877 |
| `bio_rep_african_tortoise_001` | 1024×1024 | (130, 307, 897, 746) | 42.87% | thân | THẤP | Crop/zoom hoặc re-render ×1.4579 |
| `bio_rep_panther_chameleon_001` | 1024×1024 | (77, 276, 883, 832) | 54.30% | thân | THẤP | Crop/zoom hoặc re-render ×1.1511 |
| `bio_rep_blue_tongued_skink_001` | 1024×1024 | (80, 456, 995, 656) | 19.53% | thân | THẤP | Crop/zoom hoặc re-render ×3.2000 |
| `bio_rep_box_turtle_001` | 1024×1024 | (152, 334, 854, 745) | 40.14% | thân | THẤP | Crop/zoom hoặc re-render ×1.5572 |
| `bio_rep_frilled_lizard_001` | 1024×1024 | (0, 169, 1024, 1024) | 83.50% | thân | CAO | Pad hoặc re-render ×0.7485 |
| `bio_rep_corn_snake_001` | 1024×1024 | (143, 363, 834, 711) | 33.98% | thân | THẤP | Crop/zoom hoặc re-render ×1.8391 |
| `bio_rep_five_lined_skink_001` | 1024×1024 | (108, 446, 986, 693) | 24.12% | thân | THẤP | Crop/zoom hoặc re-render ×2.5911 |
| `bio_rep_spiny_tailed_lizard_001` | 1024×1024 | (70, 447, 1000, 636) | 18.46% | thân | THẤP | Crop/zoom hoặc re-render ×3.3862 |

### landmarks

| ID | Canvas | BBox | Chiều cao | Loại | Kết quả | Hành động / hệ số |
|---|---|---|---:|---|---|---|
| `geo_land_eiffel_tower_001` | 1024×1024 | (294, 179, 729, 844) | 64.94% | phẳng | CAO | Pad hoặc re-render ×0.8854 |
| `geo_land_pisa_tower_001` | 1024×1024 | (401, 180, 622, 844) | 64.84% | phẳng | CAO | Pad hoặc re-render ×0.8867 |
| `geo_land_great_wall_001` | 1024×1024 | (189, 299, 835, 725) | 41.60% | phẳng | THẤP | Crop/zoom hoặc re-render ×1.3822 |
| `geo_land_sphinx_001` | 1024×1024 | (165, 213, 858, 811) | 58.40% | phẳng | ĐẠT | Giữ nguyên |
| `geo_land_giza_pyramid_001` | 1024×1024 | (113, 252, 911, 771) | 50.68% | phẳng | THẤP | Crop/zoom hoặc re-render ×1.1345 |
| `geo_land_taj_mahal_001` | 1024×1024 | (153, 221, 871, 802) | 56.74% | phẳng | ĐẠT | Giữ nguyên |
| `geo_land_golden_gate_001` | 1024×1024 | (221, 179, 805, 805) | 61.13% | phẳng | CAO | Pad hoặc re-render ×0.9406 |
| `geo_land_big_ben_001` | 1024×1024 | (403, 179, 620, 844) | 64.94% | phẳng | CAO | Pad hoặc re-render ×0.8854 |
| `geo_land_colosseum_001` | 1024×1024 | (189, 278, 835, 746) | 45.70% | phẳng | THẤP | Crop/zoom hoặc re-render ×1.2581 |
| `geo_land_statue_of_liberty_001` | 1024×1024 | (410, 183, 613, 844) | 64.55% | phẳng | CAO | Pad hoặc re-render ×0.8908 |

### vietnamese_alphabet

| ID | Canvas | BBox | Chiều cao | Loại | Kết quả | Hành động / hệ số |
|---|---|---|---:|---|---|---|
| `lan_alp_h_001` | 1024×1024 | (272, 194, 751, 829) | 62.01% | phẳng | CAO | Pad hoặc re-render ×0.9272 |
| `lan_alp_i_001` | 1024×1024 | (229, 263, 795, 760) | 48.54% | phẳng | THẤP | Crop/zoom hoặc re-render ×1.1847 |
| `lan_alp_k_001` | 1024×1024 | (388, 194, 636, 829) | 62.01% | phẳng | CAO | Pad hoặc re-render ×0.9272 |
| `lan_alp_l_001` | 1024×1024 | (345, 194, 679, 829) | 62.01% | phẳng | CAO | Pad hoặc re-render ×0.9272 |
| `lan_alp_m_001` | 1024×1024 | (266, 194, 758, 829) | 62.01% | phẳng | CAO | Pad hoặc re-render ×0.9272 |
| `lan_alp_n_001` | 1024×1024 | (250, 208, 773, 816) | 59.38% | phẳng | ĐẠT | Giữ nguyên |
| `lan_alp_o_001` | 1024×1024 | (197, 194, 826, 829) | 62.01% | phẳng | CAO | Pad hoặc re-render ×0.9272 |
| `lan_alp_ocirc_001` | 1024×1024 | (167, 286, 856, 737) | 44.04% | phẳng | THẤP | Crop/zoom hoặc re-render ×1.3055 |
| `lan_alp_ohorn_001` | 1024×1024 | (354, 194, 669, 829) | 62.01% | phẳng | CAO | Pad hoặc re-render ×0.9272 |
| `lan_alp_p_001` | 1024×1024 | (212, 231, 812, 793) | 54.88% | phẳng | THẤP | Crop/zoom hoặc re-render ×1.0477 |

### world_fairy_tales

| ID | Canvas | BBox | Chiều cao | Loại | Kết quả | Hành động / hệ số |
|---|---|---|---:|---|---|---|
| `lit_wta_snow_white_001` | 1024×1024 | (340, 288, 725, 762) | 46.29% | thân | THẤP | Crop/zoom hoặc re-render ×1.3502 |
| `lit_wta_red_riding_hood_001` | 1024×1024 | (254, 276, 770, 748) | 46.09% | thân | THẤP | Crop/zoom hoặc re-render ×1.3559 |
| `lit_wta_hansel_gretel_001` | 1024×1024 | (178, 280, 869, 746) | 45.51% | thân | THẤP | Crop/zoom hoặc re-render ×1.3734 |
| `lit_wta_jack_beanstalk_001` | 1024×1024 | (338, 246, 701, 778) | 51.95% | thân | THẤP | Crop/zoom hoặc re-render ×1.2030 |
| `lit_wta_sleeping_beauty_001` | 1024×1024 | (240, 318, 785, 754) | 42.58% | thân | THẤP | Crop/zoom hoặc re-render ×1.4679 |
| `lit_wta_tin_soldier_001` | 1024×1024 | (434, 274, 589, 752) | 46.68% | thân | THẤP | Crop/zoom hoặc re-render ×1.3389 |
| `lit_wta_pinocchio_001` | 1024×1024 | (347, 289, 691, 759) | 45.90% | thân | THẤP | Crop/zoom hoặc re-render ×1.3617 |
| `lit_wta_aladdin_001` | 1024×1024 | (285, 296, 749, 740) | 43.36% | thân | THẤP | Crop/zoom hoặc re-render ×1.4414 |
| `lit_wta_ali_baba_001` | 1024×1024 | (205, 274, 839, 764) | 47.85% | thân | THẤP | Crop/zoom hoặc re-render ×1.3061 |
| `lit_wta_three_little_pigs_001` | 1024×1024 | (82, 331, 946, 723) | 38.28% | thân | THẤP | Crop/zoom hoặc re-render ×1.6327 |

## Danh sách đề nghị re-render / chỉnh bố cục

Các ảnh dưới đây là **ứng viên** re-render hoặc chỉnh bố cục, không phải quyết định bắt buộc; hệ số tới trung điểm ngưỡng, cần review bố cục và đo lại sau xử lý. Chưa quyết định dual-variant `image_real`.

- **sea_creatures**: `bio_sea_shark_001` (THẤP, ×1.2774); `bio_sea_octopus_001` (THẤP, ×1.1307); `bio_sea_clownfish_001` (THẤP, ×1.1985); `bio_sea_seaturtle_001` (THẤP, ×1.4035); `bio_sea_stingray_001` (THẤP, ×1.3333); `bio_sea_coral_001` (THẤP, ×1.0667).
- **europe_countries**: `geo_eur_france_001` (THẤP, ×1.3412); `geo_eur_germany_001` (THẤP, ×1.3953); `geo_eur_italy_001` (THẤP, ×1.7166); `geo_eur_spain_001` (THẤP, ×1.4326); `geo_eur_netherlands_001` (THẤP, ×1.5020); `geo_eur_united_kingdom_001` (THẤP, ×1.3693); `geo_eur_switzerland_001` (THẤP, ×1.5743); `geo_eur_greece_001` (THẤP, ×1.9242); `geo_eur_portugal_001` (THẤP, ×1.3693); `geo_eur_sweden_001` (THẤP, ×1.8994).
- **world_figures**: không có ứng viên theo ngưỡng.
- **space**: `sci_spa_he_mat_trau_001` (THẤP, ×1.6080); `sci_spa_sao_hoa_001` (THẤP, ×1.3474); `sci_spa_sao_thu_001` (THẤP, ×1.5648); `sci_spa_sao_chom_hayley_001` (THẤP, ×1.6931); `sci_spa_thien_ga_andromeda_001` (THẤP, ×1.6754); `sci_spa_ve_sat_nhan_tao_001` (THẤP, ×1.9512); `sci_spa_tau_khong_gian_apollo11_001` (THẤP, ×1.2075); `sci_spa_trai_khong_gian_iss_001` (THẤP, ×1.6040); `sci_spa_vang_dai_tieng_hanh_tinh_001` (THẤP, ×2.0915).
- **reptiles**: `bio_rep_freshwater_crocodile_001` (THẤP, ×2.1262); `bio_rep_leopard_gecko_001` (THẤP, ×1.7877); `bio_rep_african_tortoise_001` (THẤP, ×1.4579); `bio_rep_panther_chameleon_001` (THẤP, ×1.1511); `bio_rep_blue_tongued_skink_001` (THẤP, ×3.2000); `bio_rep_box_turtle_001` (THẤP, ×1.5572); `bio_rep_frilled_lizard_001` (CAO, ×0.7485); `bio_rep_corn_snake_001` (THẤP, ×1.8391); `bio_rep_five_lined_skink_001` (THẤP, ×2.5911); `bio_rep_spiny_tailed_lizard_001` (THẤP, ×3.3862).
- **landmarks**: `geo_land_eiffel_tower_001` (CAO, ×0.8854); `geo_land_pisa_tower_001` (CAO, ×0.8867); `geo_land_great_wall_001` (THẤP, ×1.3822); `geo_land_giza_pyramid_001` (THẤP, ×1.1345); `geo_land_golden_gate_001` (CAO, ×0.9406); `geo_land_big_ben_001` (CAO, ×0.8854); `geo_land_colosseum_001` (THẤP, ×1.2581); `geo_land_statue_of_liberty_001` (CAO, ×0.8908).
- **vietnamese_alphabet**: `lan_alp_h_001` (CAO, ×0.9272); `lan_alp_i_001` (THẤP, ×1.1847); `lan_alp_k_001` (CAO, ×0.9272); `lan_alp_l_001` (CAO, ×0.9272); `lan_alp_m_001` (CAO, ×0.9272); `lan_alp_o_001` (CAO, ×0.9272); `lan_alp_ocirc_001` (THẤP, ×1.3055); `lan_alp_ohorn_001` (CAO, ×0.9272); `lan_alp_p_001` (THẤP, ×1.0477).
- **world_fairy_tales**: `lit_wta_snow_white_001` (THẤP, ×1.3502); `lit_wta_red_riding_hood_001` (THẤP, ×1.3559); `lit_wta_hansel_gretel_001` (THẤP, ×1.3734); `lit_wta_jack_beanstalk_001` (THẤP, ×1.2030); `lit_wta_sleeping_beauty_001` (THẤP, ×1.4679); `lit_wta_tin_soldier_001` (THẤP, ×1.3389); `lit_wta_pinocchio_001` (THẤP, ×1.3617); `lit_wta_aladdin_001` (THẤP, ×1.4414); `lit_wta_ali_baba_001` (THẤP, ×1.3061); `lit_wta_three_little_pigs_001` (THẤP, ×1.6327).
