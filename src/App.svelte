<script>
    import { onMount } from 'svelte';
    import { writable } from 'svelte/store';

    let message = '';
    let contactId = '';
    let messages = [];
    let isLoading = false;
    let error = null;
    let phoneSubmitted = false;

    // Carrega contactId do localStorage
    onMount(() => {
        const storedContactId = localStorage.getItem('contactId');
        if (storedContactId) {
            contactId = storedContactId;
            phoneSubmitted = true;
        }
    });

    // URL da API (substitua pela URL real da sua API no Railway)
    const API_URL = 'https://apichatpub-production.up.railway.app/chat';

    function validatePhone(phone) {
        const cleaned = phone.replace(/\D/g, '');
        return cleaned.length >= 10;
    }

    async function submitPhone(event) {
        event.preventDefault();
        if (!validatePhone(contactId)) {
            error = 'Por favor, insira um número de telefone válido.';
            return;
        }
        localStorage.setItem('contactId', contactId);
        phoneSubmitted = true;
        error = null;
    }

    async function sendMessage(event) {
        event.preventDefault();
        if (!message.trim()) return;

        isLoading = true;
        error = null;

        try {
            const response = await fetch(API_URL, {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/json',
                },
                body: JSON.stringify({
                    message,
                    contact_id: contactId,
                }),
            });

            if (!response.ok) {
                throw new Error(`Erro: ${response.statusText}`);
            }

            const data = await response.json();
            messages = [...messages, { role: 'user', content: message }, { role: 'assistant', content: data.response }];
            message = '';
        } catch (err) {
            error = err.message;
        } finally {
            isLoading = false;
        }
    }
</script>

<div class="chat-container">
    <h1 class="text-2xl font-bold text-center mb-4">WebChatAI</h1>
    {#if phoneSubmitted}
        <div class="chat-messages">
            {#if messages.length === 0}
                <p class="text-gray-500 text-center">Inicie uma conversa!</p>
            {:else}
                {#each messages as msg, index}
                    <div class="message {msg.role === 'user' ? 'user' : 'assistant'}" key={index}>
                        <p class="text-sm"><strong>{msg.role === 'user' ? 'Você' : 'Assistente'}:</strong> {msg.content}</p>
                    </div>
                {/each}
            {/if}
        </div>
        {#if error}
            <p class="error">{error}</p>
        {/if}
        <form on:submit|preventDefault={sendMessage} class="input-form">
            <input
                type="text"
                bind:value={message}
                placeholder="Digite sua mensagem..."
                disabled={isLoading}
            />
            <button type="submit" disabled={isLoading}>
                {isLoading ? 'Enviando...' : 'Enviar'}
            </button>
        </form>
    {:else}
        <div class="phone-form">
            <h2 class="text-xl font-semibold mb-4">Insira seu número de telefone</h2>
            {#if error}
                <p class="error">{error}</p>
            {/if}
            <form on:submit|preventDefault={submitPhone}>
                <input
                    type="tel"
                    bind:value={contactId}
                    placeholder="Ex.: +5511999999999"
                    class="mb-4"
                />
                <button type="submit">Continuar</button>
            </form>
        </div>
    {/if}
</div>

<style>
    .chat-container {
        max-width: 672px;
        margin: 0 auto;
        padding: 16px;
        height: 100vh;
        display: flex;
        flex-direction: column;
    }
    .chat-messages {
        flex: 1;
        overflow-y: auto;
        background: white;
        border-radius: 8px;
        box-shadow: 0 2px 4px rgba(0, 0, 0, 0.1);
        padding: 16px;
        margin-bottom: 16px;
    }
    .message {
        margin-bottom: 8px;
        padding: 8px;
        border-radius: 8px;
        max-width: 80%;
    }
    .user {
        margin-left: auto;
        background-color: #dbeafe;
    }
    .assistant {
        margin-right: auto;
        background-color: #d1fae5;
    }
    .input-form {
        display: flex;
        gap: 8px;
    }
    input {
        flex: 1;
        padding: 8px;
        border: 1px solid #d1d5db;
        border-radius: 8px;
    }
    input:focus {
        outline: none;
        ring: 2px solid #3b82f6;
    }
    button {
        padding: 8px 16px;
        background-color: #3b82f6;
        color: white;
        border-radius: 8px;
    }
    button:hover:not(:disabled) {
        background-color: #2563eb;
    }
    button:disabled {
        background-color: #93c5fd;
    }
    .error {
        color: #ef4444;
        margin-bottom: 8px;
    }
    .phone-form {
        max-width: 400px;
        margin: 0 auto;
        padding: 16px;
    }
</style>