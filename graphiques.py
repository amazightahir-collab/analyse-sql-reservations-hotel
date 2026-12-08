"""Graphiques du README, construits à partir des CSV de resultats/."""
import pathlib
import pandas as pd
import matplotlib.pyplot as plt

R = pathlib.Path(__file__).resolve().parent
res, img = R / "resultats", R / "images"
plt.rcParams.update({"font.family": "DejaVu Sans", "font.size": 11, "axes.spines.top": False, "axes.spines.right": False})
CITY, RESORT = "#2563eb", "#f59e0b"

# 1. Annulations par délai de réservation
a = pd.read_csv(res / "02_annulations_a.csv")
lab = a.tranche_delai.str[3:]
x = range(len(a))
fig, ax = plt.subplots(figsize=(8, 4.2))
ax.bar([i - 0.2 for i in x], a.annulation_city_pct, 0.4, color=CITY, label="City Hotel (Lisbonne)")
ax.bar([i + 0.2 for i in x], a.annulation_resort_pct, 0.4, color=RESORT, label="Resort Hotel (Algarve)")
for i, (c, r) in enumerate(zip(a.annulation_city_pct, a.annulation_resort_pct)):
    ax.text(i - 0.2, c + 1, f"{c:.0f}%", ha="center", fontsize=9)
    ax.text(i + 0.2, r + 1, f"{r:.0f}%", ha="center", fontsize=9)
ax.set_xticks(list(x), lab)
ax.set_ylabel("Taux d'annulation (%)")
ax.set_xlabel("Délai entre la réservation et l'arrivée")
ax.set_title("Plus on réserve tôt, plus on annule", loc="left", fontweight="bold")
ax.legend(frameon=False)
fig.tight_layout(); fig.savefig(img / "annulations_delai.png", dpi=160); plt.close(fig)

# 2. Saisonnalité du prix moyen par nuit
s = pd.read_csv(res / "03_saisonnalite.csv", parse_dates=["mois"])
fig, ax = plt.subplots(figsize=(9, 4.2))
for h, col, name in [("City Hotel", CITY, "City Hotel (Lisbonne)"), ("Resort Hotel", RESORT, "Resort Hotel (Algarve)")]:
    d = s[s.hotel == h]
    ax.plot(d.mois, d.prix_moyen_nuit, color=col, lw=2.2, label=name)
ax.set_ylabel("Prix moyen par nuit (€)")
ax.set_title("Le resort multiplie son prix par 3 à 4 en été, l'hôtel urbain varie bien moins", loc="left", fontweight="bold")
ax.legend(frameon=False)
fig.tight_layout(); fig.savefig(img / "saisonnalite_prix.png", dpi=160); plt.close(fig)

# 3. Segments : part des réservations vs part du CA vs annulation
g = pd.read_csv(res / "05_segments.csv")
g = g[g.part_reservations_pct >= 1]
x = range(len(g))
fig, ax = plt.subplots(figsize=(8.5, 4.2))
ax.bar([i - 0.2 for i in x], g.part_reservations_pct, 0.4, color="#94a3b8", label="Part des réservations")
ax.bar([i + 0.2 for i in x], g.part_ca_pct, 0.4, color="#16a34a", label="Part du chiffre d'affaires")
ax2 = ax.twinx()
ax2.plot(list(x), g.taux_annulation_pct, "o-", color="#dc2626", label="Taux d'annulation")
ax2.set_ylim(0, 70); ax2.set_ylabel("Taux d'annulation (%)", color="#dc2626")
ax2.spines["top"].set_visible(False)
ax.set_xticks(list(x), g.segment)
ax.set_ylabel("%")
ax.set_title("Les groupes : 17 % des réservations, 7 % du CA, 61 % d'annulations", loc="left", fontweight="bold")
h1, l1 = ax.get_legend_handles_labels(); h2, l2 = ax2.get_legend_handles_labels()
ax.legend(h1 + h2, l1 + l2, frameon=False, loc="upper right")
fig.tight_layout(); fig.savefig(img / "segments.png", dpi=160); plt.close(fig)
print("ok")
