# PROJE: Türkiye İllerinin Sosyoekonomik Göstergelerle Çok Değişkenli Analizi (TÜİK 2024)

library(readxl)

# 1. VERİ OKUMA VE TEMİZLEME (ETL)
ham_veri <- read_excel("rapor-2.xls", skip = 3)

# Tamamen boş olan sütunları otomatik temizle (Geriye 1 il + 6 gösterge sütunu kalır)
veri <- ham_veri[, colSums(!is.na(ham_veri)) > 0]
colnames(veri) <- c("Il", "Hekim_Sayisi", "GSYH_Bin_TL", "Net_Goc_Hizi", 
                    "Okuma_Yazma", "Isgucu_Katilma", "Issizlik_Orani")

# "Türkiye" toplam satırını ve boş satırları çıkarma (Tam 81 il kalır)
veri <- veri[!is.na(veri$Il) & veri$Il != "Türkiye", ]

# Türkçe virgülleri noktaya çevirip sayısal (numeric) formata dönüştürme
sayisal_sutunlar <- colnames(veri)[-1]
for (sutun in sayisal_sutunlar) {
  veri[[sutun]] <- as.numeric(gsub(",", ".", as.character(veri[[sutun]])))
}

veri <- as.data.frame(veri)
rownames(veri) <- veri$Il
X <- as.matrix(veri[, -1])

cat("Gözlem Sayısı (İl):", nrow(X), "| Değişken Sayısı:", ncol(X), "\n")
print(summary(veri[, -1]))

# 2. ÇOK DEĞİŞKENLİ TEMEL MATRİSLER (KOVARYANS & KORELASYON)
R_matris <- cor(X)
print("=== KORELASYON MATRİSİ (R) ===")
print(round(R_matris, 3))

# 3. AYKIRI GÖZLEM ANALİZİ (MAHALANOBIS UZAKLIĞI)
D2 <- mahalanobis(X, colMeans(X), cov(X))
kritik_deger <- qchisq(0.99, df = ncol(X)) # %99 güven düzeyi (Ki-kare, sd=6)
aykiri_iller <- data.frame(Il = rownames(X), Mahalanobis_D2 = round(D2, 2))
aykiri_iller <- aykiri_iller[aykiri_iller$Mahalanobis_D2 > kritik_deger, ]

cat("\n=== MAHALANOBIS AYKIRI DEĞERLER (Kritik Değer:", round(kritik_deger, 2), ") ===\n")
print(aykiri_iller[order(-aykiri_iller$Mahalanobis_D2), ])

# 4. TEMEL BİLEŞENLER ANALİZİ (PCA - Korelasyon Matrisi Üzerinden)
pca_sonuc <- prcomp(X, center = TRUE, scale. = TRUE)
cat("\n=== PCA AÇIKLANAN VARYANS ORANLARI ===\n")
print(summary(pca_sonuc))
cat("\n=== PCA DEĞİŞKEN YÜKLERİ (LOADINGS) ===\n")
print(round(pca_sonuc$rotation[, 1:2], 3))

# Görsel 1: PCA Biplot Grafiği
biplot(pca_sonuc, scale = 0, cex = c(0.65, 0.85), col = c("navy", "darkred"),
       main = "Türkiye İlleri Sosyoekonomik PCA Biplot (2024)",
       xlab = "PC1: Sosyoekonomik Refah ve Beşeri Sermaye (%54.2)",
       ylab = "PC2: İşgücü Piyasası Baskısı ve Göç (%15.8)")
abline(h = 0, v = 0, lty = 2, col = "gray")

# 5. HİYERARŞİK KÜMELEME ANALİZİ (WARD YÖNTEMİ)
X_std <- scale(X)
uzaklik <- dist(X_std, method = "euclidean")
hc <- hclust(uzaklik, method = "ward.D2")
kumeler <- cutree(hc, k = 4)
veri$Kume <- kumeler

# Görsel 2: Dendrogram (81 İlin Sosyoekonomik Kümeleri)
plot(hc, cex = 0.55, hang = -1, main = "81 İlin Sosyoekonomik Hiyerarşik Kümelemesi (Ward)",
     xlab = "İller", ylab = "Öklid Uzaklığı", sub = "")
rect.hclust(hc, k = 4, border = c("red", "blue", "darkgreen", "purple"))

# Küme Ortalamaları Özeti
cat("\n=== KÜME BAZINDA SOSYOEKONOMİK ORTALAMALAR ===\n")
print(aggregate(veri[, 2:7], by = list(Kume = veri$Kume), FUN = function(x) round(mean(x), 2)))""