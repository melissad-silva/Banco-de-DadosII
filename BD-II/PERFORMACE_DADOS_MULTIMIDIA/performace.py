import os
import time
import mysql.connector

# Configurações de conexão e caminhos
DB_CONFIG = {
    'host': 'localhost',
    'user': 'root',
    'password': 'rootpassword',
    'database': 'db_performance'
}

PASTA_ORIGEM = 'imagens_origem'
PASTA_STORAGE = 'imagens_storage'

# Garantir que a pasta de armazenamento externo existe
os.makedirs(PASTA_STORAGE, exist_ok=True)

def conectar_banco():
    return mysql.connector.connect(**DB_CONFIG)

def inicializar_banco():
    conn = conectar_banco()
    cursor = conn.cursor()
    
    # Tabela para abordagem BLOB
    cursor.execute("""
        CREATE TABLE IF NOT EXISTS tabela_blob (
            id INT AUTO_INCREMENT PRIMARY KEY,
            nome_arquivo VARCHAR(255),
            dados_blob LONGBLOB
        )
    """)
    
    # Tabela para abordagem PATH
    cursor.execute("""
        CREATE TABLE IF NOT EXISTS tabela_path (
            id INT AUTO_INCREMENT PRIMARY KEY,
            nome_arquivo VARCHAR(255),
            caminho_sistema VARCHAR(512)
        )
    """)
    
    # Limpar dados de testes anteriores
    cursor.execute("TRUNCATE TABLE tabela_blob")
    cursor.execute("TRUNCATE TABLE tabela_path")
    
    conn.commit()
    cursor.close()
    conn.close()
    print("✓ Banco de dados inicializado e tabelas limpas.")

def carregar_imagens_origem():
    formatos_suportados = ('.jpg', '.jpeg', '.png', '.bmp')
    imagens = [f for f in os.listdir(PASTA_ORIGEM) if f.lower().endswith(formatos_suportados)]
    if len(imagens) < 10:
        print(f"⚠️ Atenção: Você tem apenas {len(imagens)} imagens na pasta '{PASTA_ORIGEM}'. O ideal são pelo menos 10.")
    return imagens

# ==========================================
# TESTES DE INSERÇÃO (ESCRITA NO BANCO)
# ==========================================

def teste_insercao_blob(lista_imagens):
    conn = conectar_banco()
    cursor = conn.cursor()
    
    inicio = time.time()
    
    for nome in lista_imagens:
        caminho_completo = os.path.join(PASTA_ORIGEM, nome)
        with open(caminho_completo, 'rb') as f:
            dados_binarios = f.read()
            
        sql = "INSERT INTO tabela_blob (nome_arquivo, dados_blob) VALUES (%s, %s)"
        cursor.execute(sql, (nome, dados_binarios))
        
    conn.commit()
    fim = time.time()
    
    cursor.close()
    conn.close()
    return fim - inicio

def teste_insercao_path(lista_imagens):
    conn = conectar_banco()
    cursor = conn.cursor()
    
    inicio = time.time()
    
    for nome in lista_imagens:
        caminho_origem = os.path.join(PASTA_ORIGEM, nome)
        caminho_destino = os.path.join(PASTA_STORAGE, nome)
        
        # 1. Copia o arquivo físico para o diretório externo fora do SGBD
        with open(caminho_origem, 'rb') as f_origem:
            dados = f_origem.read()
        with open(caminho_destino, 'wb') as f_destino:
            f_destino.write(dados)
            
        # 2. Grava apenas o PATH no MySQL
        sql = "INSERT INTO tabela_path (nome_arquivo, caminho_sistema) VALUES (%s, %s)"
        cursor.execute(sql, (nome, caminho_destino))
        
    conn.commit()
    fim = time.time()
    
    cursor.close()
    conn.close()
    return fim - inicio

# ==========================================
# TESTES DE BUSCA (LEITURA)
# ==========================================

def teste_busca_blob(nome_arquivo):
    conn = conectar_banco()
    cursor = conn.cursor()
    
    inicio = time.time()
    
    sql = "SELECT nome_arquivo, dados_blob FROM tabela_blob WHERE nome_arquivo = %s"
    cursor.execute(sql, (nome_arquivo,))
    resultado = cursor.fetchone()
    
    # Simula o consumo/leitura do arquivo binário vindo do banco
    if resultado:
        _ = resultado[1] 
        
    fim = time.time()
    cursor.close()
    conn.close()
    return fim - inicio

def teste_busca_path(nome_arquivo):
    conn = conectar_banco()
    cursor = conn.cursor()
    
    inicio = time.time()
    
    # 1. Busca o PATH no banco
    sql = "SELECT caminho_sistema FROM tabela_path WHERE nome_arquivo = %s"
    cursor.execute(sql, (nome_arquivo,))
    resultado = cursor.fetchone()
    
    # 2. Abre o arquivo físico correspondente no sistema de arquivos
    if resultado:
        caminho_físico = resultado[0]
        with open(caminho_físico, 'rb') as f:
            _ = f.read()
            
    fim = time.time()
    cursor.close()
    conn.close()
    return fim - inicio

# ==========================================
# FLUXO PRINCIPAL
# ==========================================

if __name__ == "__main__":
    print("=== INICIANDO AMBIENTE DE TESTE DE PERFORMANCE ===")
    
    # 1. Preparar o Banco
    inicializar_banco()
    
    # 2. Coletar Imagens
    imagens = carregar_imagens_origem()
    if not imagens:
        print("❌ Erro: Coloque arquivos de imagem dentro da pasta 'imagens_origem' antes de rodar.")
        exit()
        
    print(f"-> Iniciando testes com {len(imagens)} imagens.")
    
    # 3. Executar Escrita
    tempo_escrita_blob = teste_insercao_blob(imagens)
    tempo_escrita_path = teste_insercao_path(imagens)
    
    # 4. Executar Leitura (Escolhe a quinta imagem da lista para buscar)
    imagem_alvo = imagens[4]
    tempo_busca_blob = teste_busca_blob(imagem_alvo)
    tempo_busca_path = teste_busca_path(imagem_alvo)
    
    # 5. Exibir Resultados
    print("\n================== RESULTADOS ==================")
    print(f"Abordagem BLOB (Armazenamento Interno no SGBD):")
    print(f"  - Tempo de Inserção (Carga): {tempo_escrita_blob:.4f} segundos")
    print(f"  - Tempo de Busca de 1 imagem: {tempo_busca_blob:.4f} segundos")
    print("-" * 48)
    print(f"Abordagem PATH (Armazenamento Externo + Link no Banco):")
    print(f"  - Tempo de Inserção (Carga): {tempo_escrita_path:.4f} segundos")
    print(f"  - Tempo de Busca de 1 imagem: {tempo_busca_path:.4f} segundos")
    print("================================================")