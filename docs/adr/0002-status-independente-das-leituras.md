# Status de leitura é guardado, independente das leituras

O status de leitura (quero ler / lendo / lido / abandonado) é um campo informado pelo usuário, e o histórico de leituras é um registro à parte. O core não deriva um do outro, não os sincroniza e não rejeita combinações. Um leitor do código pode estranhar: derivar o status das leituras daria uma única fonte da verdade. A escolha foi deliberada, para permitir, por exemplo, marcar um livro como lido sem registrar leitura. Por isso o status pode contradizer o histórico (status "lendo" sem leitura em andamento), e isso não é bug.
