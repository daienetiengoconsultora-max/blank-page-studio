DO $test$
DECLARE
  test_owner uuid;
  test_lead uuid := gen_random_uuid();
  test_contract uuid := gen_random_uuid();
  test_token text := replace(gen_random_uuid()::text, '-', '') || replace(gen_random_uuid()::text, '-', '');
  result jsonb;
  blocked boolean := false;
BEGIN
  SELECT user_id INTO test_owner FROM public.profiles LIMIT 1;
  IF test_owner IS NULL THEN
    RAISE EXCEPTION 'Não foi possível preparar o teste sem uma conta existente.';
  END IF;
  BEGIN
    INSERT INTO public.leads(id, owner_id, full_name, phone, status)
    VALUES(test_lead, test_owner, 'Teste temporário de segurança', '27900000000', 'novo');
    INSERT INTO public.contracts(id, lead_id, owner_id, number, amount, status, body, sign_token)
    VALUES(test_contract, test_lead, test_owner, 'TEST-' || test_contract::text, 850, 'enviado', 'Teste {nome}', test_token);
    result := public.get_contract_for_signing(test_token);
    IF result->>'status' <> 'enviado' OR result->>'body' <> 'Teste Teste temporário de segurança' THEN
      RAISE EXCEPTION 'Falha: contrato ativo não retornou o conteúdo esperado.';
    END IF;
    UPDATE public.contracts SET status = 'arquivado' WHERE id = test_contract;
    BEGIN
      PERFORM public.get_contract_for_signing(test_token);
    EXCEPTION WHEN raise_exception THEN
      IF SQLERRM = 'Este contrato foi arquivado e não está disponível por este link.' THEN
        blocked := true;
      ELSE
        RAISE;
      END IF;
    END;
    IF NOT blocked THEN
      RAISE EXCEPTION 'Falha: contrato arquivado ainda pode ser lido.';
    END IF;
    IF NOT has_function_privilege('anon', 'public.get_contract_for_signing(text)', 'EXECUTE') THEN
      RAISE EXCEPTION 'Falha: contratos ativos perderam acesso pelo link público.';
    END IF;
    RAISE SQLSTATE 'PT001' USING MESSAGE = 'Testes concluídos; desfazer somente os registros temporários.';
  EXCEPTION WHEN SQLSTATE 'PT001' THEN
    NULL;
  END;
  IF EXISTS(SELECT 1 FROM public.leads WHERE id = test_lead)
     OR EXISTS(SELECT 1 FROM public.contracts WHERE id = test_contract) THEN
    RAISE EXCEPTION 'Falha: registros temporários não foram descartados.';
  END IF;
  RAISE NOTICE 'PASS: contrato ativo acessível, arquivado bloqueado, nenhum registro temporário mantido.';
END;
$test$;