# Contemporary Mediterranean Retreat - Vila Punta Chullera
# Script Ruby pentru SketchUp - genereaza volumetria de baza pe cote
#
# UTILIZARE:
#   1. SketchUp -> Window -> Ruby Console
#   2. load 'cale/catre/villa_volumetrie_sketchup.rb'
#
# Genereaza: Subsol, Parter, Etaj (cu loggia decalata), Acoperis in doua ape,
# arcada intrare si arcada Garden Suite, organizate pe layere (Tags).

model = Sketchup.active_model
model.start_operation('Villa CMR - Volumetrie', true)
ents = model.active_entities
layers = model.layers

def get_layer(layers, name)
  layers[name] || layers.add(name)
end

def add_box(ents, layers, x, y, z, l, d, h, name, layer_name)
  layer = get_layer(layers, layer_name)
  grp = ents.add_group
  grp.layer = layer
  pts = [
    [x, y, z],
    [x + l, y, z],
    [x + l, y + d, z],
    [x, y + d, z]
  ]
  face = grp.entities.add_face(pts)
  face.reverse! if face.normal.z > 0
  face.pushpull(h)
  grp.name = name
  grp
end

# -----------------------------------------------------------
# DATE GENERALE (metri) - conform plan/sectiune/fatade cotate
# -----------------------------------------------------------
L          = 18.0   # lungime cladire
D          = 7.5    # adancime cladire
H_SOCLU    = 0.3
H_PARTER   = 3.3    # h structura (interior 3.00)
H_ETAJ     = 3.1    # h structura (interior 2.80)
H_SUBSOL   = 2.5
RIDGE_RISE = 1.75   # inaltime coama peste cornisa
LOGGIA     = 3.0    # lungime loggia etaj (latura Suita 1, spre mare)
EAVE       = 0.5    # streasina

# -----------------------------------------------------------
# SUBSOL - sub Garden Suite + Circulatie (cota -2.50 .. 0.00)
# zona x: 12.00 .. 18.00 (6.00m), toata adancimea
# -----------------------------------------------------------
add_box(ents, layers, 12.m, 0.m, (-H_SUBSOL).m, 6.m, D.m, H_SUBSOL.m,
        'Subsol', 'Subsol')

# -----------------------------------------------------------
# PARTER (0.00 .. 3.30), 18.00 x 7.50
# -----------------------------------------------------------
add_box(ents, layers, 0.m, 0.m, 0.m, L.m, D.m, H_PARTER.m,
        'Parter', 'Parter')

# -----------------------------------------------------------
# ETAJ (3.30 .. 6.40), decalat: incepe dupa loggia (x = 3.00)
# 15.00 x 7.50 -> 3 suite identice de 5.00 m
# -----------------------------------------------------------
add_box(ents, layers, LOGGIA.m, 0.m, H_PARTER.m, (L - LOGGIA).m, D.m, H_ETAJ.m,
        'Etaj', 'Etaj')

# -----------------------------------------------------------
# ACOPERIS - doua ape, coama paralela cu fatada lunga (axa X)
# profil triunghiular extrudat pe toata lungimea + streasina
# -----------------------------------------------------------
z0 = H_PARTER + H_ETAJ
roof_layer = get_layer(layers, 'Acoperis')
roof_grp = ents.add_group
roof_grp.layer = roof_layer
profile = [
  [0, -EAVE.m, z0.m],
  [0, (D + EAVE).m, z0.m],
  [0, (D / 2.0).m, (z0 + RIDGE_RISE).m]
]
face = roof_grp.entities.add_face(profile)
face.reverse! if face.normal.x < 0
face.pushpull((L + 2 * EAVE).m)
roof_grp.transform!(Geom::Transformation.new([-EAVE.m, 0, 0]))
roof_grp.name = 'Acoperis'

# -----------------------------------------------------------
# Nota: geometria arcadelor (nise/firide) se recomanda a fi modelata manual
# in SketchUp folosind instrumentul Arc + Push/Pull pe baza cotelor din
# fatada-sud.svg si fatada-vest.svg (arcada intrare ~1.50 m latime,
# arcada Garden Suite ~2.00 m latime, arcada loggie etaj ~2.60 m latime).

model.commit_operation

UI.messagebox("Volumetrie generata: Subsol, Parter, Etaj, Acoperis (cf. cote 18.00 x 7.50 m).")
