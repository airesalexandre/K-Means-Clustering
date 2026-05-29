#
# IAC 2023/2024 k-means
# 
# Grupo: 2
# Campus: Alameda
#
# Autores:
# 110421, Alexandre Aires
# 110442, Duarte Claro
# 109416, Pedro Verissimo
#
# Tecnico/ULisboa


# ALGUMA INFORMACAO ADICIONAL PARA CADA GRUPO:
# - A "LED matrix" deve ter um tamanho de 32 x 32
# - O input e' definido na seccao .data. 
# - Abaixo propomos alguns inputs possiveis. Para usar um dos inputs propostos, basta descomentar 
#   esse e comentar os restantes.
# - Encorajamos cada grupo a inventar e experimentar outros inputs.
# - Os vetores points e centroids estao na forma x0, y0, x1, y1, ...


# Variaveis em memoria
.data

#Input A - linha inclinada
#n_points:    .word 9
#points:      .word 0,0, 1,1, 2,2, 3,3, 4,4, 5,5, 6,6, 7,7 8,8

#Input B - Cruz
#n_points:    .word 5
#points:     .word 4,2, 5,1, 5,2, 5,3 6,2

#Input C
#n_points:    .word 23
#points: .word 0,0, 0,1, 0,2, 1,0, 1,1, 1,2, 1,3, 2,0, 2,1, 5,3, 6,2, 6,3, 6,4, 7,2, 7,3, 6,8, 6,9, 7,8, 8,7, 8,8, 8,9, 9,7, 9,8

#Input D
n_points:    .word 30
points:      .word 16, 1, 17, 2, 18, 6, 20, 3, 21, 1, 17, 4, 21, 7, 16, 4, 21, 6, 19, 6, 4, 24, 6, 24, 8, 23, 6, 26, 6, 26, 6, 23, 8, 25, 7, 26, 7, 20, 4, 21, 4, 10, 2, 10, 3, 11, 2, 12, 4, 13, 4, 9, 4, 9, 3, 8, 0, 10, 4, 10



# Valores de centroids e k a usar na 1a parte do projeto:
#centroids:   .word 0,0
#k:           .word 1

# Valores de centroids, k e L a usar na 2a parte do prejeto:
centroids:   .word 0,0, 10,0, 0,10
k:           .word 3
L:           .word 10

# Abaixo devem ser declarados o vetor clusters (2a parte) e outras estruturas de dados
# que o grupo considere necessarias para a solucao:
clusters: .zero 120 #(4 bytes * pontos)




#Definicoes de cores a usar no projeto 

colors:      .word 0xff0000, 0x00ff00, 0x0000ff  # Cores dos pontos do cluster 0, 1, 2, etc.

.equ         black      0
.equ         white      0xffffff
.equ         blue       0x00d2f0
.equ         pink       0xff00f0


#comentarios de consola

screencleaned: .string "ecra limpo\n"
clusterprinted: .string "cluster impresso\n"
centroidcalculated: .string "centroid calculado\n"
centroidprinted: .string "centroid impresso\n"
mainsingleclusterterminated: .string "mainsinglecluster terminado\n"
centroidsInicializados:.string "centroids inicializados\n"
clustersPintados: .string "clusters pintados\n"
centroidsRecalculados: .string "centroids recalculados\n"


# Codigo
 
.text
    # Chama funcao principal da 1a parte do projeto
    #jal mainSingleCluster
    #la a0, mainsingleclusterterminated
    #li a7, 4
    #ecall
    jal cleanScreen
    # Descomentar na 2a parte do projeto:
    jal mainKMeans
    
    #Termina o programa (chamando chamada sistema)
    li a7, 10
    ecall


### printPoint
# Pinta o ponto (x,y) na LED matrix com a cor passada por argumento
# Nota: a implementacao desta funcao ja' e' fornecida pelos docentes
# E' uma funcao auxiliar que deve ser chamada pelas funcoes seguintes que pintam a LED matrix.
# Argumentos:
# a0: x
# a1: y
# a2: cor

printPoint:
    li a3, LED_MATRIX_0_HEIGHT
    sub a1, a3, a1
    addi a1, a1, -1
    li a3, LED_MATRIX_0_WIDTH
    mul a3, a3, a1
    add a3, a3, a0
    slli a3, a3, 2
    li a0, LED_MATRIX_0_BASE
    add a3, a3, a0   # addr
    sw a2, 0(a3)
    jr ra
    

### cleanScreen
# Limpa todos os pontos do ecr?
# Argumentos: nenhum
# Retorno: nenhum

cleanScreen:
    # POR IMPLEMENTAR (1a parte)
    li a0, LED_MATRIX_0_BASE
    li a2, LED_MATRIX_0_BASE
    li t4, 4092
    li t5, 0
    li t6, 2048
    li a1, white
    add a2, a2, t4
    clean_cicle:
        beq t5, t6, fim_clean
        sw a1, 0(a0)
        sw a1, 0(a2)
        addi a0, a0, 4
        addi a2, a2, -4
        addi t5, t5, 4
        j clean_cicle
    fim_clean:
        la a0, screencleaned
        li a7, 4
        ecall
        jr ra
    
### printClusters
# Pinta os agrupamentos na LED matrix com a cor correspondente.
# Argumentos: nenhum
# Retorno: nenhum

printClusters:
    # POR IMPLEMENTAR (1a e 2a parte)
    sw ra, -4(sp)
    la a4, n_points
    la a5, points
    lw t2, 0(a4)
    addi t0, x0, 1
    add t1, x0, x0
    slli t0, t0, 3
    li a2, pink
    loop:
        beq t1, t2, fim_loop
        lw a0, 0(a5)
        lw a1, 4(a5)
        addi t1, t1, 1
        jal printPoint
        add a5, a5, t0
        j loop
    fim_loop:
        lw ra, -4(sp)
        la a0, clusterprinted
        li a7, 4
        ecall
        jr ra


### printCentroids
# Pinta os centroides na LED matrix
# Nota: deve ser usada a cor preta (black) para todos os centroides
# Argumentos: nenhum
# Retorno: nenhum

printCentroids:
    # POR IMPLEMENTAR (1a e 2a parte)
    sw ra, -4(sp)     #guardar endereco        ainda so da print de 1 centroid
    la t0, centroids
    lw a0, 0(t0)
    lw a1, 4(t0)
    li a2, black
    
    jal printPoint
    
    lw ra, -4(sp)
    la a0, centroidprinted
    li a7, 4
    ecall
    jr ra
    

### calculateCentroids
# Calcula os k centroides, a partir da distribuicao atual de pontos associados a cada agrupamento (cluster)
# Argumentos: nenhum
# Retorno: nenhum

calculateCentroids:
    # POR IMPLEMENTAR (1a e 2a parte)
    sw ra, -4(sp)
    la a4, n_points
    la a5, points
    la a6, centroids
    la a2, clusters
    
    add t2, x0, x0
    add t3, x0, x0
    lw t0, 0(a4)
    add t1, x0, x0
    ciclo_centroid:
        beq t1, t0, fim_ciclo_centroid
        lw a0, 0(a5)
        lw a1, 4(a5)
        add t2, t2, a0
        add t3, t3, a1
        addi t1, t1, 1
        addi a5, a5, 8
        j ciclo_centroid
    fim_ciclo_centroid:
        div t2, t2, t0
        div t3, t3, t0
        sw t2, 0(a6)        #guardar nos centroides
        sw t3, 4(a6)
        lw ra, -4(sp)
        la a0, centroidcalculated
        li a7, 4
        ecall
        jr ra


### mainSingleCluster
# Funcao principal da 1a parte do projeto.
# Argumentos: nenhum
# Retorno: nenhum

mainSingleCluster:

    #1. Coloca k=1 (caso nao esteja a 1)
    # POR IMPLEMENTAR (1a parte)
    sw ra, 4(sp)
    la t0, k
    li t1, 1
    bne t0, t1, coloca_k_um
    coloca_k_um:
        add t0, x0, t1

    #2. cleanScreen
    # POR IMPLEMENTAR (1a parte)
    
    jal cleanScreen
    
    #3. printClusters
    # POR IMPLEMENTAR (1a parte)
    
    jal printClusters

    #4. calculateCentroids
    # POR IMPLEMENTAR (1a parte)
    
    jal calculateCentroids
    
    #5. printCentroids
    # POR IMPLEMENTAR (1a parte)
    
    jal printCentroids

    #6. Termina
    lw ra, 4(sp)
    jr ra



### manhattanDistance
# Calcula a distancia de Manhattan entre (x0,y0) e (x1,y1)
# Argumentos:
# a0, a1: x0, y0
# a2, a3: x1, y1
# Retorno:
# a0: distance

manhattanDistance:
    # Calculate the absolute difference |x1 - x0|
    sub t0, a2, a0          # t0 = x1 - x0
    bgez t0, positive_x_diff # if (x1 - x0) >= 0, branch to positive_x_diff
    neg t0, t0              # t0 = -(x1 - x0)
    
    positive_x_diff:

        # Calculate the absolute difference |y1 - y0|
        sub t1, a3, a1          # t1 = y1 - y0
        bgez t1, positive_y_diff # if (y1 - y0) >= 0, branch to positive_y_diff
        neg t1, t1              # t1 = -(y1 - y0)
    
    positive_y_diff:

        # Add the absolute differences to get the Manhattan distance
        add a0, t0, t1          # a0 = |x1 - x0| + |y1 - y0|

    # Return from the function
    jr ra

### nearestCluster
# Determina o centroide mais perto de um dado ponto (x,y).
# Argumentos:
# a0, a1: (x, y) point
# Retorno:
# a0: cluster index

nearestCluster:
    # POR IMPLEMENTAR (2a parte)
    sw ra, -16(sp)
    la a4, centroids
    add t5, x0, x0    # meter t5 a 0 para ciclo
    lw t6, k    # load do k
    add s1, a0, x0    # guardar x no s1
    addi t2, x0, 124    # meter t2 a (numero alto)
    loopDistance:
        bge t5, t6, fimLoopDistance
        lw a2, 0(a4)    # guardar coord do centroid
        lw a3, 4(a4)
        jal manhattanDistance
        add t1, a0, x0    # guarda distancia no t1
        add a0, s1, x0    # voltar a meter x no a0
        bge t1, t2, naoGuardaDistance
        add t2, t1, x0    # substitui t2 por t1, atualizando o valor menor
        add s0, t5, x0    # guarda index
        
        naoGuardaDistance:
        addi t5, t5, 1    #incrementar para o loop
        addi a4, a4, 8    #centroid seguinte
        j loopDistance
        
    fimLoopDistance:
        add a0, s0, x0
        lw ra, -16(sp)
        jr ra


### createCluster
# Cria/Atualiza o vetor clusters
# Argumentos: nenhum
# Retorno: nenhum

createCluster:
    sw ra, -12(sp)    # guardar return adress
    la s10, n_points
    la s4, clusters
    la s5, points
    lw s10, 0(s10)
    add s11, x0, x0
    cicloCreateCluster:
        bge s11, s10, fimcicloCreateCluster
        lw a0, 0(s5)    # argumentos de entrada de nearestCluster
        lw a1, 4(s5)
        add s6, x0, a0    # guardar coordenada x
        jal nearestCluster
        
        la a6, colors    # load das cores
        sw a0, 0(s4)    # guarda no cluster
        add t3, a0, x0    # guarda index no temporario
        add a0, s6, x0    # volta se a restaurar o x
        slli t3, t3, 2    # byte offset
        add a6, t3, a6    # a2 fica com a cor do cluster correspondente
        lw a2, 0(a6)
        jal printPoint
        
        addi s11, s11, 1    # incremento ciclo
        addi s5, s5, 8    # incremento pontos
        addi s4, s4, 4    # incremento clusters
        j cicloCreateCluster
    fimcicloCreateCluster:
        la a0, clustersPintados
        li a7, 4
        ecall
        lw ra, -12(sp)    # devolver return adress
        jr ra
        
### recalculaCentroids
# recalcula os centroids e substitui os antigos pelos novos
# Argumentos: nenhum
# Retorno: nenhum

recalculaCentroids:
    sw ra, -24(sp)
    la s10, n_points
    la a4, centroids
    add a5, x0, x0    # deteta a alteracao de centroids
    lw t1, k    # para ciclo exterior
    lw s10, 0(s10)    # para ciclo interior
    add t6, x0, x0    # para ciclo exterior
    
    cicloExterior:
        bge t6, t1, fimCicloExterior
        add t4, x0, x0    # numero de pontos pertencentes ao cluster
        add t5, x0, x0    # para ciclo interior
        la s4, clusters
        la s5, points
        add a0, x0, x0    # variaveis para guardar incremento de x e y para depois calcular centroid
        add a1, x0, x0
        cicloInterior:
            bge t5, s10, fimCicloInterior
            lw s0, 0(s4)    # elemento atual do cluster
            lw s1, 0(s5)    # x do ponto atual
            lw s2, 4(s5)    # y do ponto atual
            
            bne s0, t6, naoSoma    # se o num do cluster nao for igual ao index do centroid atual
            add a0, a0, s1    # guarda no x para o cluster
            add a1, a1, s2    # guarda no y para o cluster
            
            addi t4, t4, 1    # adiciona o numero de pontos pertencentes ao cluster atual
            naoSoma:
            addi s4, s4, 4    # incremento clusters
            addi s5, s5, 8    # incremento points
            addi t5, t5, 1    # incremento ciclo interior
            j cicloInterior
            
        fimCicloInterior:
        beq t4, x0, naoPrintCoord
        div a0, a0, t4    # media do x das coord do cluster do centroid
        div a1, a1, t4    # media do y das coord do cluster do centroid
        

        add s0, a0, x0    # temporariamente guardar o novo centroid
        add s1, a1, x0
        lw a0, 0(a4)    # coord atuais do centroid
        lw a1, 4(a4)
        
        sub s3, a0, s0    # subtrair coord antigas e atuais
        sub s9, a1, s1
        add s3, s3, s9    # verificar se as coord continuam iguais
        beq s3, x0, naoPrintCoord
        
        addi a5, a5, 1    # se pintar centroid nao termina prematuramente o KMeans
        li a2, white    # pintar centroid atual de branco
        jal printPoint
        add a0, s0, x0    # restituir novo centroid
        add a1, s1, x0
        sw a0, 0(a4)    # guardar novas coordenadas do centroid
        sw a1, 4(a4)
        li a2, black    # cor para centroid
        jal printPoint    # imprime novo centroid
        naoPrintCoord:
        
        addi a4, a4, 8    # incremento centroids
        addi t6, t6, 1    # incremento ciclo exterior
        j cicloExterior
    
    fimCicloExterior:
        la a0, centroidsRecalculados
        li a7, 4
        ecall
        lw ra, -24(sp)
        jr ra

### printCentroids2
# Pinta os centroides na LED matrix
# Nota: deve ser usada a cor preta (black) para todos os centroides
# Argumentos: nenhum
# Retorno: nenhum

printCentroids2:
    # POR IMPLEMENTAR (1a e 2a parte)
    sw ra, -4(sp)
    add t1, x0, x0
    lw t2, k
    la t0, centroids
    li a2, black
    add a0, x0, x0
    add a1, x0, x0
    cicloCentroids2:
        bge t1, t2, fimCicloCentroids2
        lw a0, 0(t0)
        lw a1, 4(t0)
        jal printPoint
        addi t0, t0, 8
        addi t1, t1, 1
        j cicloCentroids2
    fimCicloCentroids2:
    lw ra, -4(sp)
    la a0, centroidsRecalculados
    li a7, 4
    ecall
    jr ra


### initializeCentroids
# Cria centroides pseudo-aleatorios
# Argumentos: nenhum
# Retorno: nenhum

initializeCentroids:
    sw ra, -64(sp)
    addi t0, x0, 31
    li a2, black
    la s2, centroids
    lw s0, k
    add t1, x0, x0
    loopAleatorio:
        bge t1, s0, fimLoopAleatorio
        li a7, 30
        ecall
        rem a0, a0, t0
        bgt a0, x0, naoSimetricoY
        neg a0, a0
    naoSimetricoY:
        add a3, a0, x0    # guarda o valor do y
        li a7, 30
        ecall
        rem a0, a0, t0
        bgt a0, x0, naoSimetricoX
        neg a0, a0
    naoSimetricoX:
        add a1, a3, x0    # devolver o y
        sw a0, 0(s2)
        sw a1, 4(s2)
        jal printPoint
        addi s2, s2, 8
        addi t1, t1, 1
        j loopAleatorio
    fimLoopAleatorio:
        la a0, centroidsInicializados
        li a7, 4
        ecall
        lw ra, -64(sp)
        jr ra
    
    
### mainKMeans
# Executa o algoritmo *k-means*.
# Argumentos: nenhum
# Retorno: nenhum

mainKMeans:  
    # POR IMPLEMENTAR (2a parte)
    sw ra, -20(sp)
    lw s7, L
    add s8, x0, x0
    jal initializeCentroids
    mainKMeansCiclo:
        bge s8, s7, fimMainKMeansCiclo
        jal createCluster
        jal recalculaCentroids
        beq a5, x0, fimMainKMeansCiclo
        addi s8, s8, 1
        j mainKMeansCiclo
    fimMainKMeansCiclo:
        jal createCluster
        jal printCentroids2
    lw ra, -20(sp)
    jr ra