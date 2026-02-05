window.addEventListener('message', (e) => {
    if (e.data.action === 'open') {
        document.getElementById('garage').style.display = 'block'
        document.getElementById('title').innerText = e.data.label

        const list = document.getElementById('list')
        list.innerHTML = ''

        e.data.vehicles.forEach(v => {
            const div = document.createElement('div')
            div.className = `vehicle ${v.state}`
            div.innerHTML = `${v.plate} - ${v.state.toUpperCase()}`

            const actions = document.createElement('div')
            actions.className = 'actions'

            const spawnBtn = document.createElement('button')
            spawnBtn.innerText = 'Spawn'
            spawnBtn.onclick = () => {
                fetch(`https://${GetParentResourceName()}/spawn`, {
                    method: 'POST',
                    body: JSON.stringify({ id: v.id, garage: e.data.garage })
                })
            }

            const previewBtn = document.createElement('button')
            previewBtn.innerText = 'Preview'
            previewBtn.onclick = () => {
                fetch(`https://${GetParentResourceName()}/preview`, {
                    method: 'POST',
                    body: JSON.stringify({ id: v.id, garage: e.data.garage })
                })
            }

            const transferBtn = document.createElement('button')
            transferBtn.innerText = 'Transfer'
            transferBtn.onclick = () => {
                const target = prompt('Target citizenid:')
                if (!target) return
                fetch(`https://${GetParentResourceName()}/transfer`, {
                    method: 'POST',
                    body: JSON.stringify({ plate: v.plate, target })
                })
            }

            const impoundBtn = document.createElement('button')
            impoundBtn.innerText = 'Impound'
            impoundBtn.onclick = () => {
                const reason = prompt('Reason (optional):') || 'Impounded'
                fetch(`https://${GetParentResourceName()}/impound`, {
                    method: 'POST',
                    body: JSON.stringify({ plate: v.plate, reason })
                })
            }

            actions.appendChild(spawnBtn)
            actions.appendChild(previewBtn)
            actions.appendChild(transferBtn)
            actions.appendChild(impoundBtn)
            div.appendChild(actions)

            list.appendChild(div)
        })
    }
})

function closeUI() {
    fetch(`https://${GetParentResourceName()}/close`, { method: 'POST' })
}
