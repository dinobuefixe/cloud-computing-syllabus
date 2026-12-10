## Executar e escalar a aplicação de votação

### Portas

| Serviço | Endereço no host        | Notas                                                        |
|---------|-------------------------|--------------------------------------------------------------|
| proxy   | http://localhost:5000   | Ponto de entrada da votação, com balanceamento entre replicas |
| result  | http://localhost:5001   | Instância única                                              |

O serviço `vote` não publica porta no host. Cada replica escuta na porta 80 dentro do próprio container, e só o `proxy` está ligado à porta 5000 do host. Como apenas um container usa essa porta, o `--scale` pode criar quantas replicas de `vote` forem necessárias sem conflito.

### Subir e escalar

```bash
docker compose up --build -d --scale vote=3
docker compose ps
```

Todas as replicas de `vote` devem aparecer como `healthy`, e o `proxy` deve estar `running`.

### Como o proxy distribui as requisições

O proxy é uma imagem nginx com o arquivo `proxy/nginx.conf` copiado durante o build. Ele usa o DNS interno do Docker (127.0.0.11) para resolver o nome `vote`, que devolve os endereços de todas as replicas em execução. O nginx faz essa resolução a cada requisição, então, ao aumentar ou reduzir o número de replicas, não é preciso reiniciar o proxy.

Como o `nginx.conf` é copiado na hora do build, qualquer alteração nele exige `docker compose up --build -d`.

### Acessar as aplicações

- Votação: http://localhost:5000
- Resultados: http://localhost:5001

### Confirmar que as requisições chegam a containers diferentes

Cada página de votação mostra, no rodapé, o ID do container que respondeu ("Processed by container ID ..."). Para ver a distribuição, envie várias requisições e conte os IDs:

```bash
for i in $(seq 1 12); do
  curl -s http://localhost:5000/ | grep -o 'container ID [0-9a-f]*'
done | sort | uniq -c
```

A saída deve mostrar os IDs das três replicas, com contagens próximas umas das outras.

Para associar cada ID a um container:

```bash
docker compose ps -q vote | xargs docker inspect --format '{{.Config.Hostname}} {{.Name}}'
```

O `Hostname` de um container é o seu ID curto, então os valores batem com os do rodapé.

Se o `grep` não encontrar nada, confira o texto do rodapé em `vote/templates/index.html` e ajuste o padrão.

### Verificação rápida

```bash
docker compose ps                                  # vote com 3 replicas, todas healthy
curl -s http://localhost:5000/ | grep -o 'container ID [0-9a-f]*'
```

Se o `for` mostrar só um ID, rode `docker compose exec proxy nslookup vote`. O resultado deve listar três endereços.