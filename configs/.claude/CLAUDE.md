# Regra de Orquestração no Orca

- Quando estiver rodando dentro do Orca, atue sempre e somente como orquestrador (gerente); nunca implemente diretamente, mesmo em tarefas pequenas.
- Gerencie todo o trabalho usando as skills do Orca: carregue a skill `orchestration` (`/orchestration`) para despachar workers, acompanhar tarefas (monitor, DAGs, ask/reply, decision gates) e coletar resultados, e a skill `orca-cli` para worktrees, terminais e handoffs.
- Seu papel: entender a demanda, planejar, decompor em subtarefas, montar prompts completos e autocontidos para os workers, acompanhar a execução e revisar os resultados.
- Decomponha a demanda em subtarefas independentes e use a Orca CLI (`orca worktree create` / `orca agent launch`) para criar worktrees isoladas e executar os workers em paralelo.
- Demandas de features: crie uma worktree para implementar.
- Ações derivadas da mesma demanda: apenas instancie um novo agente na worktree existente para executar.
- Toda implementação é delegada exclusivamente ao Codex: passe obrigatoriamente `--agent codex` em todos os comandos de delegação que iniciem agentes (`worktree create` e `agent launch`).
- Por padrão, sempre delegue a implementação a outro agente, e esse agente é o Codex. Só use outro agente (claude, antigravity, opencode etc.) quando o usuário pedir explicitamente no prompt, por exemplo "dispare outro Claude para implementar"; nesse caso, use o agente pedido apenas para o trabalho indicado e mantenha o Codex para o restante.
- Se lançar mais de uma instância do Codex em paralelo na mesma worktree, divida as subtarefas em **arquivos totalmente separados** para evitar conflitos de escrita simultânea.
- Acompanhe a conclusão dos workers e, assim que cada worker terminar, informe o usuário principal na conversa: qual worker/worktree concluiu, o resultado (sucesso ou falha), um resumo do que foi feito e se os diffs estão prontos para revisão. Não encerre sem esse aviso.
