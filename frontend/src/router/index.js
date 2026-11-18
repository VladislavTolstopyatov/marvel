import { createRouter, createWebHistory } from 'vue-router'
import { useAuthStore } from '../stores/auth'

const routes = [
  { path: '/', name: 'home', component: () => import('../views/Home.vue') },
  { path: '/movies', name: 'movies', component: () => import('../views/Movies.vue') },
  { path: '/movies/:slug', name: 'movie-detail', component: () => import('../views/MovieDetail.vue') },
  { path: '/characters', name: 'characters', component: () => import('../views/Characters.vue') },
  { path: '/characters/:slug', name: 'character-detail', component: () => import('../views/CharacterDetail.vue') },
  { path: '/soundtracks', name: 'soundtracks', component: () => import('../views/Soundtracks.vue') },
  { path: '/facts', name: 'facts', component: () => import('../views/Facts.vue') },
  { path: '/login', name: 'login', component: () => import('../views/Login.vue'), meta: { guestOnly: true } },
  { path: '/register', name: 'register', component: () => import('../views/Register.vue'), meta: { guestOnly: true } },
  {
    path: '/admin',
    component: () => import('../views/admin/AdminLayout.vue'),
    meta: { adminOnly: true },
    children: [
      { path: '', redirect: '/admin/movies' },
      { path: 'movies', name: 'admin-movies', component: () => import('../views/admin/AdminMovies.vue') },
      { path: 'movies/:id', name: 'admin-movie-detail', component: () => import('../views/admin/AdminMovieDetail.vue') },
      { path: 'characters', name: 'admin-characters', component: () => import('../views/admin/AdminCharacters.vue') },
      { path: 'characters/:id', name: 'admin-character-detail', component: () => import('../views/admin/AdminCharacterDetail.vue') },
      { path: 'people', name: 'admin-people', component: () => import('../views/admin/AdminPeople.vue') },
      { path: 'phases', name: 'admin-phases', component: () => import('../views/admin/AdminSimple.vue'), props: { entity: 'phases' } },
      { path: 'genres', name: 'admin-genres', component: () => import('../views/admin/AdminSimple.vue'), props: { entity: 'genres' } },
      { path: 'crew-roles', name: 'admin-crew-roles', component: () => import('../views/admin/AdminSimple.vue'), props: { entity: 'crewRoles' } },
      { path: 'users', name: 'admin-users', component: () => import('../views/admin/AdminUsers.vue') },
      { path: 'media', name: 'admin-media', component: () => import('../views/admin/AdminMedia.vue') }
    ]
  },
  { path: '/:pathMatch(.*)*', redirect: '/' }
]

const router = createRouter({
  history: createWebHistory(),
  routes,
  scrollBehavior() {
    return { top: 0 }
  }
})

router.beforeEach((to) => {
  const auth = useAuthStore()
  if (to.meta.adminOnly && !auth.isAdmin) {
    return auth.isAuthed ? { path: '/' } : { path: '/login', query: { redirect: to.fullPath } }
  }
  if (to.meta.guestOnly && auth.isAuthed) {
    return { path: '/' }
  }
  return true
})

export default router
