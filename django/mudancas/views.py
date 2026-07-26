from django.db import connection
from django.shortcuts import render


def pagina_inicial(request):
    with connection.cursor() as cursor:
        cursor.execute(
            """
            SELECT id, descricao
            FROM teste_inicial
            ORDER BY id
            """
        )

        colunas = [coluna[0] for coluna in cursor.description]
        registros = [
            dict(zip(colunas, linha))
            for linha in cursor.fetchall()
        ]

    contexto = {
        "registros": registros,
    }

    return render(
        request,
        "mudancas/pagina_inicial.html",
        contexto,
    )