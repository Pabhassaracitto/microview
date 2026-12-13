EM NHẬN PRO-087-PROF20 — nhánh arena/52f38e0d-microview

## Khai báo
- THƯ-87 / PACK-87 — bổ sung 10 nghề mới trong realm `people`, category `jobs`.
- Nhánh `arena/52f38e0d-microview`, từ base `d77fd2c1147fa25dbe8c44f604b225bc7190c0eb`.
- Kiểm 3 lớp nhận việc: MAILBOX/AGENT-SYNC đang 📬 trống đợt 9; `gh pr list --search PRO-087-PROF20` không có kết quả; `git log --all --grep PRO-087-PROF20` không có commit trước ⇒ NHẬN.

## Danh sách dự kiến
1. `job_pro_nurse_011` — Y tá (Nurse)
2. `job_pro_mechanic_012` — Thợ sửa xe (Auto Mechanic)
3. `job_pro_baker_013` — Thợ làm bánh (Baker)
4. `job_pro_tailor_014` — Thợ may (Tailor)
5. `job_pro_librarian_015` — Thủ thư (Librarian)
6. `job_pro_scientist_016` — Nhà khoa học (Scientist)
7. `job_pro_musician_017` — Nhạc sĩ (Musician)
8. `job_pro_dancer_018` — Vũ công (Dancer)
9. `job_pro_photographer_019` — Nhiếp ảnh gia (Photographer)
10. `job_pro_gardener_020` — Người làm vườn (Gardener)

## CẦN GATEWAY (thợ KHÔNG tự làm)
- Sau khi hoàn thiện, hợp nhất 10 bits vào `assets/data/starter_pack.json`, điền `audio_vi`, synth 10 MP3 và tăng seed version +1.
- Không cần thêm RealmInfo/nhãn category (realm `people` + category `jobs` đã có).
