# 1. Estructura de Datos Central: Nodo del Árbol de Prefijos (Trie)
mutable struct NodoTrie
    hijos::Dict{Char, NodoTrie}
    es_fin_palabra::Bool
end

# Constructor por defecto
NodoTrie() = NodoTrie(Dict{Char, NodoTrie}(), false)

# Función para poblar el diccionario en nuestro Árbol
function insertar_palabra!(raiz::NodoTrie, palabra::String)
    nodo_actual = raiz
    for letra in palabra
        # Si la letra no es un hijo, creamos una nueva rama
        if !haskey(nodo_actual.hijos, letra)
            nodo_actual.hijos[letra] = NodoTrie()
        end
        # Avanzamos al siguiente nodo
        nodo_actual = nodo_actual.hijos[letra]
    end
    # Marcamos el último nodo como una palabra válida
    nodo_actual.es_fin_palabra = true
end

# 2. Algoritmo de Búsqueda (DFS con Backtracking)
function buscar_palabras(tablero::Matrix{Char}, diccionario::NodoTrie)
    filas, columnas = size(tablero)
    palabras_encontradas = Set{String}()
    
    # 8 Direcciones posibles (ortogonales y diagonales)
    direcciones = [
        (-1, -1), (-1, 0), (-1, 1),
        ( 0, -1),          ( 0, 1),
        ( 1, -1), ( 1, 0), ( 1, 1)
    ]

    # Función recursiva interna (Closure)
    function dfs!(f::Int, c::Int, nodo::NodoTrie, prefijo::String, visitados::Set{Tuple{Int, Int}})
        # Si llegamos a un nodo que marca el fin de una palabra, la guardamos
        if nodo.es_fin_palabra
            push!(palabras_encontradas, prefijo)
        end

        # Marcamos la celda actual como visitada para no reutilizarla en esta recursión
        push!(visitados, (f, c))

        # Exploramos a los vecinos
        for (df, dc) in direcciones
            nf, nc = f + df, c + dc
            
            # Verificamos límites del tablero y que la celda no haya sido visitada
            if 1 <= nf <= filas && 1 <= nc <= columnas && !in((nf, nc), visitados)
                letra_vecina = tablero[nf, nc]
                
                # ¡LA MAGIA DEL TRIE!: Solo continuamos si la letra vecina es un prefijo válido
                if haskey(nodo.hijos, letra_vecina)
                    dfs!(nf, nc, nodo.hijos[letra_vecina], prefijo * letra_vecina, visitados)
                end
            end
        end

        # BACKTRACKING: Desmarcamos la celda al regresar para que otras rutas puedan usarla
        pop!(visitados, (f, c))
    end

    # 3. Lanzar la búsqueda desde cada celda del tablero
    for f in 1:filas
        for c in 1:columnas
            letra_inicio = tablero[f, c]
            if haskey(diccionario.hijos, letra_inicio)
                visitados_iniciales = Set{Tuple{Int, Int}}()
                dfs!(f, c, diccionario.hijos[letra_inicio], string(letra_inicio), visitados_iniciales)
            end
        end
    end

    # Devolver un Vector ordenado alfabéticamente a partir del Set
    return sort(collect(palabras_encontradas))
end

# --- EJECUCIÓN DEL PROGRAMA ---

println("Inicializando sistema de búsqueda...")

# Construimos nuestro "Diccionario"
palabras_validas = ["GATO", "GOL", "OLA", "LAGO", "SOL", "SAL", "ROSA", "TOLAR", "ATO", "ROLA"]
raiz_trie = NodoTrie()

for p in palabras_validas
    insertar_palabra!(raiz_trie, p)
end

# Creamos un tablero 3x3 (Nota: la sintaxis de espacios y punto y coma crea una matriz 2D en Julia)
tablero_boggle = [
    'G' 'A' 'T';
    'L' 'O' 'S';
    'A' 'R' 'A'
]

println("\nTablero:")
display(tablero_boggle) # display() formatea matrices bonito en la consola

println("\nBuscando palabras válidas...")
resultado = buscar_palabras(tablero_boggle, raiz_trie)

println("\nPalabras encontradas ($(length(resultado))):")
for palabra in resultado
    println("- $palabra")
end