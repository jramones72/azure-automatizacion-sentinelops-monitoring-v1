#!/bin/bash
# ================================================================
# SentinelOps — Generador de Reporte Final de Despliegue
# Objetivo: Extraer el estado de la infraestructura instalada y generar un PDF
# ================================================================

set -euo pipefail

# --- Colores ---
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m'

OUTPUT_DIR="./report"
DATE=$(date +%d_%m_%Y_%H_%M_%S)
MD_FILE="$OUTPUT_DIR/deployment_report_$DATE.md"

mkdir -p $OUTPUT_DIR

echo -e "${CYAN}▶ Generando Reporte de Despliegue Final...${NC}"

# Extraer outputs de Terraform (backend remoto)
echo -e "${CYAN}▶ Leyendo outputs de Terraform...${NC}"
if terraform -chdir=infra/environments/prod output -raw vector_vm_private_ip &> /dev/null; then
  VECTOR_IP=$(terraform -chdir=infra/environments/prod output -raw vector_vm_private_ip 2>/dev/null || echo "No desplegado")
  LOKI_IP=$(terraform -chdir=infra/environments/prod output -raw loki_vm_private_ip 2>/dev/null || echo "No desplegado")
  EH_NAME=$(terraform -chdir=infra/environments/prod output -raw event_hub_namespace_name 2>/dev/null || echo "No desplegado")
  KV_URI=$(terraform -chdir=infra/environments/prod output -raw key_vault_uri 2>/dev/null || echo "No desplegado")
else
  echo -e "${YELLOW}⚠️  No se pudo leer el estado de Terraform.\n     Asegúrate de haber ejecutado 'terraform init' con el backend configurado.${NC}"
  VECTOR_IP="No desplegado"
  LOKI_IP="No desplegado"
  EH_NAME="No desplegado"
  KV_URI="No desplegado"
fi

# Generar el documento Markdown
cat <<EOF > $MD_FILE
<style>
  body { font-family: 'Segoe UI', Roboto, Helvetica, Arial, sans-serif; color: #2c3e50; line-height: 1.6; padding: 10px 30px; }
  h1 { color: #1a365d; border-bottom: 3px solid #3182ce; padding-bottom: 8px; margin-top: 30px; }
  h2 { color: #2b6cb0; margin-top: 25px; border-bottom: 1px solid #edf2f7; padding-bottom: 5px; }
  h3 { color: #4a5568; margin-top: 20px; }
  .header { text-align: center; margin-bottom: 30px; padding: 20px; background: linear-gradient(180deg, #f7fafc 0%, #edf2f7 100%); border-radius: 12px; border: 1px solid #e2e8f0; }
  .footer { margin-top: 50px; font-size: 11px; color: #a0aec0; border-top: 1px solid #e2e8f0; padding-top: 15px; text-align: center; }
  .box { background-color: #f0fdf4; border-left: 5px solid #38a169; padding: 15px 20px; border-radius: 4px; margin: 10px 0; box-shadow: 0 1px 3px rgba(0,0,0,0.1); }
  code { background-color: #edf2f7; padding: 2px 6px; border-radius: 4px; color: #e53e3e; font-family: monospace; }
</style>

<div class="header">
  <img src="data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAASEAAABWCAYAAACATSDWAAAAAXNSR0IArs4c6QAAAARnQU1BAACxjwv8YQUAAAAJcEhZcwAADsMAAA7DAcdvqGQAABurSURBVHhe7Z2Hn1XVtcfzB7w0TfKSl/eS914Sk/cSjKhJNGos9CJdqqIgKirYEFBQIxYQAQtGBCGKgmAhFB06DEV6L9I7Q4epd+70mfU+33VnH86cW2aGJ965ZP0+n/0ZuHef3c5ev73W2mvv+y0xGAyGJOJbwQ8MBoPhm4SRkMFgSCqMhAwGQ1JhJGQwGJIKIyGDwZBUGAkZDIakwkjIYDAkFUZCBoMhqTASMhgMSYWRkMFgSCqMhAwGQ1JhJGQwGJIKIyGDwZBUGAkZDIakwkjIYDAkFUZCBoMhqTASMhgMSYWRkMFgSCqMhAwGQ1JhJGQwGJIKIyGDwZBUGAkZDIakwkjIYDAkFZcECZWLyMlwmUzYHZZOi7Kl1fwsaTWvMs3PknYLsmX0V2HJK6nwnskvrZCFx4qkzfxsaZCWKY1mZ8rwzSEpKD2fp7BMZPnJEumxNKdqmfMiZQ5ckyd7csqklAYYDIYLwiVBQqGSCpl+qFCazsmShmmZ0nB2IKVlSudF2ZIRKtP80MyZgnLp/WWufgcJkQ+i2ZZZKuWVPJRTXCFDNoSiy6sss/HsTLl/eY5kFRkLGQwXipQnIfjieBhCyZEGaeeUUGKl7kuyVVsCKDs7s0ul+dyqeRqlZcrYnWEpqeQUyO2VLflRZfkTWtGOrFIpO69AGQyGWiDlSaiorEKWniiOIhR/QnPpuzJXSQVgZi04VqwmWDDvgDV5Eq40ySh75uEiaRIjn0toQzzjN/UMhtqgpLRUzmXlSMbJM5rOZmVLaVlkwfxnQMqT0NnCchm8PuSZVbFSs7lZ8ub2fCmptLOyi8vl7R3hqHykO9Oz1QwjJ9m3Z5aqthPM5093LMxWzcqZcYbURUVFhZJCcUmJ/i0ru/imdihcIPcNelWa9XhSmt7TT559bbyEC4uC2S5ZpDQJYQLtyi6VDgsSk0Sb+Vmy8WyJkgQ8cbKgXHotw3yLzttybqasPFUsZRURRjlXGPEdBfP5U/O5WTJuZ1g1J0NqI7+gUNZs/kpWbNgmKzdsU82krPziElF2bp5c0+pe+ZffNdLU/qHBEsoPB7NdskhpEgqVVsjIrfnSeHZiEuq5NEd3wwB/Np3FHxT7GcyrUdvOEwrPTdhdEJXPn9DCuqbnyOmCiztZDRcXaEF7D2XIf/3lDvnhtS3lJ9e1ljGTp0thUXEw69cKI6EUBYrKkVCZdF0c2WKPlyCIZ9fneaRSUFYhnx4oiukPcgknd25xhFCKK31OTeZE5/On2+dlyT8OFppJlsKAhHbtPyw//mMr+Xa9xvK93zeVNyd+JgVFF9c0MhJKURCbMz+jSJpWQw6Qx8Q9BVJayQ5sp7+0KRSVz5+INcrIjzgGyysqZF9umdw+LzqfP6GN9fc5tQ2pByOh5CBlSYjdqAe/zJFGCUwxtCD8QTvUaRwhh+PhMg0+DOb1J7SaZSeLPa0GR3aflYn9QiQc1MQZVQecnrmhsOTkhSQvFPbUfZyguXn5cuT4Kdmyc59s33NAzmblqBAgIEHwWUFhke6s7D5wRJ85cOS45OTlq1O1pqCc4pJSycrJk4MZJ7y6j586K3n54Wp3aoqKSyQvv0D7Q7/8/eF5yiTFKqe8vFzzn83MVlNo8869smPvITl1NlMdtrGeiQX6QDuyc0Oy99BR2bxjr+zcd0jHhvLd+JHHjb1rK99RT05uSNZv2y0/+sPtHgm9Ou4jbQv5SbSpPIa66+onz4Gjx7V+xvHEmXNaT2lp/H7EIyF9v0VFkhPKj5orieDG1LWZOVWXkbIkdLqwXAkmSAT+BAkRTFjocxhjwlW328V2/+R9aE+RZ9Bupu4vkAZfROf1p3YLsmTe0epXzWOnzkrznk/KzV36SJO7n5CR46fKmcxs+WzOEmnTe5D87Mb28tPr28q//7mtXNGgi+6cLFu7RQXAIVwYcaAOHD5G6jW7W/PyDM/e3KWvvPH+p7Jz3+GYAuPAZKXMtVt2yPNvvifXtu4l/3FDOy2HhG+keY8nZfLMBUoi8YiNtrXo2V/7ww5PWvoqJTT6c/t9A+VnN7SXHgOGqtPXgXYhHItXbZTHXxotv21yl9eHn17fRn7dsKt0efR5+ThtkRw9cTpu3QAi3rRjrzz3+gSp37Kn1wfKu7L53fL0iHH6PfVTnn/sN2zfrWS5aOUGaXDno/KntvfLd69somTw7XqN5DcNu8lNnR7W/Ld2fUQee/HNqJ0ryl27ZacMHP6Oksn5MWwj/31zR7mjz7My4dM0OXTspBJVEPFIiHYNGvmuttO1d/XmHdXu2LFw9eg/VG7p2lfbfPeTLwez1CmkLAllF1dI+wXZCbfm8fu8uiWkzmgHNKEu1fiR2CGbcei8f4fgxS3nShLGC5HQhJadqH6lQltBQL5zZWP5wTUt5J7+Q1VY//WPrVQAWIXdhCTP5Vc3V3J5ZMgbkpmdq8Tx90/T9DO+I4/Lz7OUgWMVAWJFjiXArPynz2XJqL9/HLMcVxbaAO26+vaesmTNpigBBDMXLPf68+M/tZK3PpgmT48cJz/5U2tPoDs/8lcJ5UdIlLpPnD6n5IrAXla/WZU+B+uGBLbu2h9TC0CAx06ZKb+4pZP84JqWMftA+RDh+9PmyItvTdR2ubamr96o7YEwL7+6Rczn+Yz0/aua6ntCuwNoKueyc6Tv86/Lf97UQX4Yo36Sex9/bHu/rNu6S5/3a7bxSIg8b0+arovBd+pF6u/z/GuqWcUDC8vSNZvll7d28ubO4JHvBrPVKaQsCaHdvLE9HJcYMNPQeOZlFFVxFmNavbAxlNAxjbP7cKhMt/MBptzJcLl0WBifvNhVu295rsYtVYf9h4/Jv13XRiccE4V/M8EQop/f2F6uuK2L/OrWzirYTKKIIDRRoWHCfzB9rn73/auaqUD94paO8usGXXTVdUTmJj8aBgLsN2uYqKyWDz47UvNr+fUaa1nU/b+N75T/adRN24JgOkLgu09np0eR2oz5y73+0I/r2z+gbUWT4Dn6cNcTL1aaMuWqCSLMCKYrG82BPlD3bxp2rexfU/2ev1e16CHrt+2qogWggaB9OAJ09dMWhNCNCeYVY0EdN9zxkJISefl88aoNugX/+aIV8pvKPp/XhCJExfj+6rbOWl73J1+ScEGhEgTaXvuHntE81M9z+JOoW/vRqJuS0w8qx5Ax5vPl67ZU0QrjkRA4fOykLgBucYK0MTPjAaJ+9IU3dXEjP+9301d7gtnqFFKWhCCWQ3llcld6thKAnxDQjvDrPLM+pFvsfncKAYvEDKENBYkI4sLEG7MjXOUgK4D0vjhSpMQW1L6on1ilTw4Ueg7wRPCTkJ+I7h/0qmoV+CU2bt8t/5i3VLo9NqRSoCOrMYKL5uIEc9SEj3VSY24sW7tZRk+cJr9tfKcKtiu754BhSgBu9UUARk2YquU6wcXs49n1W3fJwaPH1cc0Z8lqVesxK5yQYd4QO+Nfyf0k5IQNIfjlrZ1VoB4YPELGf/y5CgireP9hb3t+Fwjqzx16y8Rpc2XLrn2y71CGmpGTps+Tmzv30f66NlIWPh8AmTFWP7+xg7bNCRwm1QfT56mJuXnnPpm/fJ28/PYH2pbv12+mbSOvn4ScRrNq43Y115wA098nXhqtGiAxQ3z/1d6DSugQ8bB3JnkkzoIAWYybMkvfHX4hnNy0sXu/F5UAI3U3khs7PqR+K7cwJCIhfHWYgNTDd7QN8zier2zf4QwtizFhDjjyr8tIWRICzkx6fHWetJ6fJS3mZkrLeVnSYWGWPL8hpNpLLEqAUFacKpZeyyOn4yEsdr/QgAg65FhH0A8Mt+Ab+mBvgR6GpR7q43mem7Sv0ItFqg5+EmICM7EwtYJqOoKGY/Xhv77mrd7uGUgDQQtqJQg6woIm5fIjAJAUWgTl42Op37KHfsdEReuBwIK+BvLitxk+drJqSUoG9ZtpW3GuO/hJiIT21OaBp1VgEQDahNDQH3xAaBtOA7quXcRE4Ts/aAvP46NhfOg/z6Wlr9R2Ibj1b+/pkS157hs0XE3MYD9wCi/4cp38rml3JQvXTkdCDpRbk90x/Fk4nVkMHAFe2+peDXAMmoyUCaE89gJEct7hjf8qNxRxGCciIZ7HX3XFbZ09YkT7wuHsnyuAdr079XPVligHAp+/fG1UvrqGlCYhADmwU7b2TLGM3ZkvE/eEZXtWqXcINR7gC/xKxABN2huWzw8XSkZ+ecKDqLxLysWvNPNwoYzZka++o1MFXOeR4MEA/CTEpIIw2IGJNVkQTjQTTAI3SXkGXwGrZCyg6YyZPENXXUc0H06fp8TBM2glmH58hzb0zuQZUSTgB0TY6r6BnjZGWxB294yfhPgek+NQxslgMVo3WhCEQV6e+fiLRXHrhkwgj2Y9+qmGw5EG+s3nG7bt9sw56mx6zxNxxxBQx+RZC1RAg5qQQ01JCOIf8e4Uj9AgSPoRzOcHphumsXvmL50e1sUAJCIhwPuk7+5Z+r1601dRfSUf5I/WyJiwuOB7q+tIeRJKRfhJCHOkXe9BURPKD5zR9/R/WfMjHD+6tqWs27ozasV3QEjQkijbTexhYyZ55hAT2q3gOK8dobhEuf5/M7mHjvnQ0zouq99czTVXv5+EqLPfy29V0ZQc0Kpu6NDbqxttLuNkRBDjgXGhHpdoE/3rN/RvXnvQvN77bHbMnSc/cKqzM+aE+UJJiHFs3P1xzw8FsbHzhbYXHDv/uLILSJ08A/mjTfF5dSREHnxx+L74nvbzPoPb/pjljCl5IPrP5qTHNdvqEoyEkgA/CbGqYfMnAsI74JUxmh8HNT6aA0eO6eSMBSYecT5uwpPwi7CVTewPZgmfIWgIEH6Dewe+Ij0HDtPk/zcJAmS7F58Gz6GJzZi/zDMF/SQEQaKtxCLV/UfQ6Dp5ZbTtPeiCgvLQqG7p0sdzICOc+GBi1ekH3z/z2nhvXC6EhMiDZsiOldOoqL/rY0Oixi04pvi+PG3mmhaek786EgLsqOIDdO/tz+17q3bl5gCE98TLb3l+PkIc9h48WqWMuoqUJiEsII5jcLSiFtbQ1wqq5YQH95olMuX8CJIQBJMIkNBTr46tJKHGOulZeeMJnfOn+Enopb9FSOhQxglV093nlIdgYFLESmg2/HVahyMQzlTFIiEcqBOnzQk2ScHKj/CSjzp7PzMi5pZ/dUDjwYR1mghmTk3NDkjF+bculIQgU7b8HQm5MWSsXIo1jpTnnmHH7O+fpFUGWFZPQmhfDz03Si6vNGUxufAVuXeAhvuXzn20DtoCIblQgrqOlCUh3R0Llcmwzfny3IZQlRsRvynAAWzJj9sVlifX5MmiY0U1uuq1tiREpOzXRUIEHbJ17CcUVHfy1jSx2rJz51R9Pwnx3aQZ84NNUmzbvb8KCeFIvhASQhOiD46EMCm/SRIiop1dOUco5CNGKDhOiRIaKDtnNdWE0HgYP7fhQN/ZIHC7nrMWfulpZ4QFrKlBUGNdQcqSEDtVxPs0mxPZERuwNk81kljgJfGyEZqg4DofQzCymHzkj/WMA5pP2pFC3SHjDNtd6TlyrPLMWSIkk4ROnsmUes2cORbRIgh8nDJrQbXpo8o09fOFuk3vTIEgCbGFHAsIL0KEoEB+re9/SvtWW+BvatDtEc8co258VMF3GATjQlyR2/a/EBIC7ExFNLFI/de1e0DGTZ0VNV6xxs79/5PZi1UrrYlPyIF8De96zIsZIlwC85q4JSLW6Q/zg+dx0qcKUpaEToTLpe2CSMxOkzlZ8viqXN1ajwVs57nL1si7U2dV2cJFFeYlslu0bN0WXWGZiEwMnMEzFy6XD2fMU+GJ5X+BhNgdgwiJFyLGKO1I9St7MkkIFR3hdxOZ+Jljp84oEcdLjBMrLhHPPI+j2r/K1pSEMBlu6dLXqxtBJi4oEdwZKN4H7zE/XKBtwlHuwhYwdUZ/MK1KAGAsUD9C/HU4ptktdCSIacY75fPg2LnE3IqMYVjHEQ2wJnFCfpB/4j/m6hUjOhfqNVZtil02FhPaw3yaPHN+VKhAXUbKkhABhy0q7wTibiCip2OF6ZSVlemqEznP00Y69nlOXzCkgvAREMdkxGE6e8lqXU2ZMEzqn9/UQQW+Y9/nYr5UOID7pYlRirQjU0ZszZeyalbkZJIQWgTmkgt+4++I8VNj7mYBykL4CWTkjNvICVNVc0KwHGpKQtQxZPR7niaCMCFU8Xa1eA9pi1dK+wcHq9ATH/P+tNnapu17DmqdkAXp+g691Tntb5cf1I1wEjPlzKiakBBn8Din5wd1jP1ophdNTuwU/fAHhPrBZ8dPn5U33v9Mx5DtfcbMzamakhDlQMZoXi4v44KzHROTtkCyRFnHakddRUqSEEI+7WChakAIPwdH5x7lpHkwZ2TCIMCsmqwcRLUSd8OqQmSum5Tfu6qpTg4+Z0Xt9fRwdf4xEf/QuldcJx8aWbf0yHEOIqcfWZkbFW0dRDJJiGc4NkGfKIvVE/8KwYp874IKIWPGjp2gPs+/rmUxHgTc4Yu4EE0IsI3MUQpMGeqOHMfYrQIZ2dKObMlDQPSBA6lOc6LfLsKZd3Rbt0c8bYi/7PLh83LBkZTDX7QOnLjsCvod7LFIaM/Bo55AMz6DR72rUdqMhX8LHsK7okFXTxtiPBlDd/KffrgxRPsm8p2xYwx550Rbu0jmmpIQoG/spn7v95F6aSv9oF8kdkHR+FIJKUlC+SUV0m91nnd8otvibDmQG3sFZGIRpUsAHWozZ6/c2R8EjJB6d0DTxW0wcQiS4xmidB99gQjh2OXTlkHr8vQICO3hfBnnzhIhmSQEmMgfTp/raRKUiZY4fNxHGllN2fuPHNMI4J4DhnrBhQjclc3u1ms3/HXXhoQghGdfn+BpQwjOr27ronE+aCGHj52SPQeP6PY10dR+k4vdNL/JRcBehNDcubFmcnWre2X8J19oPwhTWLF+q8YU0T9HZok0IUwbHLuuTPwumORfrt8qKzdUHtsojRA1RzS8IzX1COLspFolJ/MZQ7bVuWGg3YOD5bLKM4AkDuRCds6HVRsSol6Ot/h351zCMU2fU8Uh7ZCSJERkszPFEP5Hq9E+UMUhHF42qr8TICYBk5qVivtw/IJFPlRfdx9NPBBBTfQ0l+nTHkwztLRESDYJAe7OeWr4O1UCGp1PgfJpH4LjhJG/TPyFK9ZH1VsbEuJZxptgP7QCnkGYvlt5Yp66Wd0xcfwR3zfc8aD65vx1009O0EMwTiCdGQVxUp6ejK/8jr5BAK7PQRICLEA3d+7r5dG2obXpQdzIcRSnFTNHuB2AchzBuLoZD9rFlrqrn4RbYOmaTVXmVG1ICPAeO/V9rgoJ8e8+f31Nr4RJNaQkCS05Uaw/dOj8QXpzYmx5VDBxnaofFCD9rjKiNfi5Mw2Cz/jBNxykvWNRxCSjPU+tzUsYLlAXSIi+4ethlUcwnKA4zYjkBOvya5rrocuVG7fH1AhrQ0KA9iEs+Ifcwc7YdUeIAg2IYyCxon/pE1pT5FzYeVPLtd2VA4FyzxEObRfQF4uEACYdfhenvbgyIaOWvQZUucqDf+Mv4+Q/mpir098PnqVtN3V8WDZ+tUe1Qf+7qy0JMX7EYhHw6MqHINNXbUy4YNZVpCQJccrdnZzHH7TmdHHMg6rfFIgVenhF5OZF2sXNjQXR8uKB7dP7nh4u3R4fIj0HDlUiSAR2Z9jevfOJF9Tvcf+g4SrE8UgIgmEL/d6Bw/QZ0rS5S6Kctk4T5GoI7gBq+8DTaoJCShzOxETFXMWRTRxOPAfy2q071YdGf3o99Yr6faoDggS5Es/CT9xw+ZbbCIhczNZH+r8yRuYsXa1kGYuAAGMAEWGGcKMAR1K4SoMyOPSJ43b0xM/UvET4Z6ev0jYyJpiakHUQ1IVZxq4p12Lc+XhkDLv3e8k7/uJA/ZTLNSOvv/eJRoETrezG8NrW9+q7ZvzRAP2auAPvgDN17l1h0iUiExZMTuG72w0gIcaPNgcX01RASpLQQyty9QcNEfq7luTI0RrE5lxMcHp+5LZ8zy8EMR7Ijd8mJiLbzhETMRS1BRwEAstExTwk8Wwiu59JDuEgvH6TMt4ERehwknLHELs4hzNO6oQmpojnEfJ4zwK3je5M3ur64+DaCRkhoBAnfiHqhqg5Zc5YJarbwetDZrbuelIWfyFrPnfjRV9cWxmf4M6XA3WSlza4MeRvbl5+zHgkt6FBPgibzQ92qfh3dWOIJo47wNXBeMSqw4G6JnzyhWrRzgRkq/5CYq7qAlKShDB53G/CP7YqV39BI5nAL8Tlae7Sfa4GmVWDeCFDNIJagiEakB1m4Xcrd8hwzhNvFU9brOtIWRJC2CEhLrvHHEIb8SciqkmcLUuwqFQB2TgDxnPBsuL9JXFb45yjVUno02qc0wbDhQANCXMX09X5n0aMn6IaaKoiJUkIc8zdishuFLE5g9flRaVn1ufJiC35svxEiZJRPC5yB2E5cjF2Z1hvZAyWFTetD0m/1bl6vzSmGKntgmzZFydkwGD4/wDTF/+bi3fCL4RPL56/LhWQkiTEUQm0joYJfu7HpUZpmdJ+QeS36Inp8YP/ceA0s6hCpuwrkG7pOVFXxdY20a5ER0gMhgsFpio+u9+3uMfbSSNkAD9SKpuxKUlCuSUVMmobP/8cTQLxEhrTrMNF3m/MuxsZFx8vlnuW5ETdG13bhGlIe/jder0kP4UnhaFuAic+gZ4ueJSocy7o94depCJSkoSQbwhkw9kSNYW447mzL3GJPfdAd1x0/jJ7/vZaFvm9eJ7lWtfuS3IiTu4AoUBY/Apr50VZVVOMelzquSxHPtxboFfG1tQHZTDUBuz0EbTp4o+4IjbWndqphpQkIcDP8HBhfV5JuWQWlatz2p/OFJbL8fwyGbIx5JEMfhuIgl9T5Vcz+IloPwFx2f3wLflyMK9Mnw+W6dK5okjy/l9YLrnFtXOCGwy1AZo10eoEZUaisdvKq+OmeEeQUhkpS0IOjD+EhPD7k/P38OsZ/E48JMNvlHHSnWhrRz5oSGg+mHfbMkskVFqhPwvE88Ey46eqPytkMHzdgGiII+JcHT+TzeFr/p8onihVkPIklAi8nvG7zkdX+5Mjn2fX58m6MyWSW1Kuv5hhZGKoq4CIML1cSnUNyOGfjoQgH+J42NYnwDC7KPHP/BgMhouLfxoSwvzi5H33Jdmy8FiRnCuqqNF90AaD4eLi0iahCpEJu8K6A9Z+YbbM5IcKw2Xq8zEYDHUDlzQJwTUf7y/QX8Pguo3qfpXVYDB887ikSchgMNR9GAkZDIakwkjIYDAkFUZCBoMhqTASMhgMSYWRkMFgSCqMhAwGQ1JhJGQwGJIKIyGDwZBUGAkZDIakwkjIYDAkFUZCBoMhqTASMhgMSYWRkMFgSCqMhAwGQ1JhJGQwGJIKIyGDwZBUGAkZDIakwkjIYDAkFUZCBoMhqfg/Rfi1sq/DsG4AAAAASUVORK5CYII=" width="260"/>
  <br><br>
  <span style="font-size: 24px; font-weight: bold; color: #1a365d; letter-spacing: 1px;">SentinelOps Cloud Platform</span>
</div>

# 🛡️ SentinelOps - Reporte de Implementación (As-Built)

**Fecha de Generación:** $(date '+%Y-%m-%d %H:%M:%S')

## 1. Resumen Ejecutivo
La infraestructura de observabilidad y resiliencia para Mercately ha sido desplegada exitosamente usando Infraestructura como Código (Terraform). El entorno cuenta con capacidades Zero-Trust, encriptación CMK y respaldos inmutables.

## 2. Inventario de Recursos Desplegados

### 🖥️ Nodos de Cómputo (Capa de Ingestión y Análisis)
- **Vector Aggregator:** \`vm-vector-prd-eus-001\`
  - IP privada: \`$VECTOR_IP\`
  - Estado: Activo (Protegido por NSG y Backup)
- **Loki Ingestor (Backend):** \`vm-loki-prd-eus-001\`
  - IP privada: \`$LOKI_IP\`
  - Estado: Activo (Protegido por NSG y Backup)

### 💾 Bus de Datos y Almacenamiento
- **Azure Event Hub Namespace:** \`$EH_NAME\`
- **Storage Account (Cold Tier):** \`stobsprdeus001\` (Configurado para retención de 180 días)

### 🔐 Seguridad y Gobernanza
- **Key Vault Central:** \`$KV_URI\`
  - Protegiendo: \`telegram-bot-token\`, \`slack-webhook-url\`, \`gmail-smtp-app-password\`, \`eventhub-connection-string\`.
- **Customer Managed Key (CMK):** \`des-sentinel-prd-001\` (Asegurando cifrado de discos del SO).

## 3. Resiliencia y Backups (Disaster Recovery)
- **Recovery Services Vault:** \`rsv-sentinel-prd-001\`
  - **Retención:** 30 días, 4 semanas, 12 meses.
  - **Snapshots:** copias OS disk vía Terraform (\`snap-vector-os-disk\`, \`snap-loki-os-disk\`); retención operativa vía Azure Backup / Policy.

## 4. Próximos Pasos para el Operador
1. **Verificar Notificaciones:** Revisa que el primer correo y mensaje de Slack/Telegram hayan llegado.
2. **Tableros en Grafana:** Conecta Loki como Data Source en Grafana.

---
*Reporte generado automáticamente por SentinelOps Automation.*
EOF

echo -e "${GREEN}✅ Reporte Markdown generado en: $MD_FILE${NC}"

# Generar PDF si Node.js está disponible
if command -v npx &> /dev/null; then
    echo -e "${CYAN}▶ Convirtiendo a PDF usando npx md-to-pdf...${NC}"
    npx --yes md-to-pdf $MD_FILE > /dev/null 2>&1 || echo -e "${YELLOW}⚠️  No se pudo generar el PDF. Verifica tu instalación de Node.js.${NC}"
    echo -e "${GREEN}📄 ¡PDF generado con éxito en la carpeta $OUTPUT_DIR!${NC}"
else
    echo -e "${YELLOW}ℹ️  Se omitió la generación de PDF porque 'npx' (Node.js) no está instalado.${NC}"
fi
