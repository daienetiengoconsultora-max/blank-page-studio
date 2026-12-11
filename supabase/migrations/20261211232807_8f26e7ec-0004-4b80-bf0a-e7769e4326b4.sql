CREATE OR REPLACE FUNCTION public.get_contract_for_signing(p_token text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_c public.contracts%rowtype;
  v_lead public.leads%rowtype;
  v_body text;
begin
  if p_token is null or length(trim(p_token)) < 16 then
    raise exception 'Link inválido.';
  end if;

  select * into v_c from public.contracts where sign_token = trim(p_token) limit 1;
  if not found then
    raise exception 'Contrato não encontrado.';
  end if;
  if v_c.status = 'arquivado' then
    raise exception 'Este contrato foi arquivado e não está disponível por este link.';
  end if;

  select * into v_lead from public.leads where id = v_c.lead_id limit 1;

  v_body := v_c.body;
  v_body := replace(v_body, '{nome}', coalesce(v_lead.full_name, ''));
  v_body := replace(v_body, '{tipo_documento}', case when v_lead.client_type = 'PJ' then 'CNPJ' else 'CPF' end);
  v_body := replace(v_body, '{documento}', coalesce(v_lead.cpf_cnpj, ''));
  v_body := replace(v_body, '{endereco}', coalesce(v_lead.address, ''));
  v_body := replace(v_body, '{telefone}', coalesce(v_lead.phone, ''));
  v_body := replace(v_body, '{email}', coalesce(v_lead.email, ''));
  v_body := replace(v_body, '{valor}', to_char(v_c.amount, 'FM999G999G990D00'));
  v_body := replace(v_body, '{numero}', coalesce(v_c.number, ''));
  v_body := replace(v_body, '{data}', to_char(v_c.contract_date::date, 'DD/MM/YYYY'));

  return jsonb_build_object(
    'id', v_c.id,
    'number', v_c.number,
    'amount', v_c.amount,
    'contract_date', v_c.contract_date,
    'status', v_c.status,
    'body', v_body,
    'client_name', coalesce(v_lead.full_name, ''),
    'client_type', coalesce(v_lead.client_type, 'PF'),
    'client_signed_at', v_c.client_signed_at,
    'client_signer_name', v_c.client_signer_name,
    'company_signed_at', v_c.company_signed_at,
    'company_signer_name', v_c.company_signer_name
  );
end;
$function$;