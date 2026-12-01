# Türkiye İllerinin Sosyoekonomik Göstergelerle Çok Değişkenli Analizi (R)

**Veri Kaynağı:** TÜİK İl Göstergeleri (2024) — 81 İl, 6 Temel Sosyoekonomik Gösterge (Kişi Başına GSYH, Net Göç Hızı, İşgücüne Katılma Oranı, İşsizlik Oranı, Bin Kişi Başına Hekim Sayısı, Okuma Yazma Oranı).

## Uygulanan Yöntemler ve Bulgular
- **Aykırı Değer Analizi (Mahalanobis Uzaklığı):** $\chi^2_{0.99, 6} = 16.81$ kritik değerine göre Ankara ($25.27$), Kocaeli ($18.82$) ve Hakkari ($17.60$) çok değişkenli uç gözlemler olarak tespit edildi.
- **Temel Bileşenler Analizi (PCA):** 6 değişkenin taşıdığı toplam varyansın **%70,0'i** ilk iki temel bileşenle (*PC1: Sosyoekonomik Refah ve Beşeri Sermaye %54,2*, *PC2: İşgücü Piyasası Baskısı %15,8*) açıklandı.
- **Hiyerarşik Kümeleme (Ward.D2):** 81 il sosyoekonomik yapılarına göre 4 ana gelişmişlik segmentine ayrıştırıldı (Metropol/Sanayi Liderleri, Gelişmekte Olan İller, Orta Düzey Geçiş İlleri, Dezavantajlı Doğu/Güneydoğu İlleri).

## Görseller
![PCA Biplot](pca_biplot.png)
![Dendrogram](dendrogram.png)
